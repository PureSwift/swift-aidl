import AIDLCore
import Binder
import Foundation
import Synchronization
import Testing

/// Writes `ICallback` and `IListener` into a temporary include root.
private func writeListenerSources() throws -> (root: URL, callback: URL, listener: URL) {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let package = root.appendingPathComponent("demo", isDirectory: true)
    try FileManager.default.createDirectory(at: package, withIntermediateDirectories: true)
    let callback = package.appendingPathComponent("ICallback.aidl")
    try """
        package demo;
        interface ICallback {
            String onEvent(String name);
        }

        """.write(to: callback, atomically: true, encoding: .utf8)
    let listener = package.appendingPathComponent("IListener.aidl")
    try """
        package demo;
        import demo.ICallback;
        interface IListener {
            void register(ICallback callback);
            @nullable ICallback current();
            String dispatch(String name);
            IBinder token();
            oneway void forget(in @nullable IBinder token);
            IListener echo(IListener listener);
        }

        """.write(to: listener, atomically: true, encoding: .utf8)
    return (root, callback, listener)
}

@Test func generatedBinderTypesMatchFixtures() throws {
    let sources = try writeListenerSources()
    defer { try? FileManager.default.removeItem(at: sources.root) }
    let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    for (source, fixture) in [(sources.callback, "GeneratedCallback.swift"), (sources.listener, "GeneratedListener.swift")] {
        let expected = try String(contentsOf: fixtures.appendingPathComponent(fixture), encoding: .utf8)
        #expect(try AIDLCompiler().compile(sourcePath: source.path, includePaths: [sources.root.path]) == expected)
    }
}

@Test func generatedCallbacksRoundTripInProcess() async throws {
    let service = ListenerService()
    let listener = IListenerProxy(remote: service)
    let callback = CallbackService()

    try await listener.register(callback)
    #expect(try await listener.dispatch("ready") == "handled ready")
    #expect(callback.events.withLock { $0 } == ["ready"])

    // In one process the callback comes back as the instance that was sent,
    // as libbinder's asInterface returns a local object.
    let current = try #require(try await listener.current())
    #expect(current as AnyObject === callback)

    #expect(try await listener.token() === service.token)
    try await listener.forget(nil)
    try await listener.forget(service.token)
    #expect(service.forgotten.withLock { $0 } == [false, true])

    // An interface parameter of the interface's own type.
    let echoed = try await listener.echo(listener)
    #expect(echoed.asBinder() === service)
}

@Test func generatedInterfacesWrapForeignBindersInProxies() throws {
    // A binder that does not implement the interface here is called remotely.
    let other = ListenerService()
    let callback = ICallbackProxy.interface(for: other)
    #expect(callback is ICallbackProxy)
    #expect(callback.asBinder() === other)

    let local = CallbackService()
    #expect(ICallbackProxy.interface(for: local) as AnyObject === local)
}

@Test func generatedInterfaceParametersUseStrongBinderLayout() async throws {
    let service = ListenerService()
    let callback = CallbackService()

    var request = Parcel()
    request.appendInterfaceToken(IListenerProxy.descriptor)
    request.appendStrongBinder(callback)
    let reply = try await service.transact(code: IListenerTransactionCode.register, data: request, flags: [])
    var reader = reply.reader()
    try reader.readException()
    #expect(reader.isAtEnd)
    #expect(service.callback.withLock { $0 } as AnyObject === callback)

    // A null binder where the interface is not @nullable is refused.
    var null = Parcel()
    null.appendInterfaceToken(IListenerProxy.descriptor)
    null.appendStrongBinder(nil)
    await #expect(throws: ParcelError.invalidLength(-1)) {
        try await service.transact(code: IListenerTransactionCode.register, data: null, flags: [])
    }
}

private final class CallbackService: ICallbackStub, @unchecked Sendable {
    let events = Mutex<[String]>([])

    override func onEvent(_ name: String) async throws -> String {
        events.withLock { $0.append(name) }
        return "handled " + name
    }
}

private final class ListenerService: IListenerStub, @unchecked Sendable {
    let callback = Mutex<(any ICallback)?>(nil)
    let forgotten = Mutex<[Bool]>([])
    let token = TokenObject()

    override func register(_ callback: any ICallback) async throws {
        self.callback.withLock { $0 = callback }
    }

    override func current() async throws -> (any ICallback)? {
        callback.withLock { $0 }
    }

    override func dispatch(_ name: String) async throws -> String {
        guard let callback = callback.withLock({ $0 }) else { throw BinderError.failedTransaction }
        return try await callback.onEvent(name)
    }

    override func token() async throws -> any IBinder { token }

    override func forget(_ token: (any IBinder)?) async throws {
        forgotten.withLock { $0.append(token === self.token) }
    }

    override func echo(_ listener: any IListener) async throws -> any IListener { listener }
}

/// A bare binder object, as an `IBinder` token is.
private final class TokenObject: BinderStub, @unchecked Sendable {
    init() {
        super.init(descriptor: "")
    }
}
