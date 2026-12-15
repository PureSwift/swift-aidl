import Binder
import Synchronization

/// `com.android.internal.infra.AndroidFuture`: a result that may arrive later,
/// which the framework passes to one-way methods as a place to send their
/// answer.
///
/// Matches `AndroidFuture.writeToParcel`:
///
/// - whether it is done, as a boolean;
/// - when done, whether it failed, as a boolean, then the result as
///   `Parcel.writeValue` writes it, or the exception (see ``RemoteError``);
/// - when not done, the binder of an `IAndroidFuture`, whose one-way
///   `complete(in AndroidFuture)` delivers the outcome.
///
/// To call a method that answers through a future, create one with
/// ``pending()``, pass it, and wait on the ``Completion``. To answer a pending
/// future that arrived from another process, call ``complete(_:)`` or
/// ``fail(_:)``.
///
/// Values are untyped on the wire, so they are ``Bundle/Value``s; parcelables
/// among them can be decoded with ``Bundle/Value/parcelable(as:)``.
public struct AndroidFuture: BinderParcelable, Sendable {

    /// Where the outcome is, or will be sent.
    public enum State: Sendable {

        /// Not done: the outcome is sent to this `IAndroidFuture`.
        case pending(any IBinder)

        /// Done, with a value or the exception it failed with.
        case completed(Result<Bundle.Value, RemoteError>)
    }

    public var state: State

    public init(_ state: State) {
        self.state = state
    }

    /// A future that is already done with `value`.
    public init(value: Bundle.Value) {
        self.init(.completed(.success(value)))
    }

    /// A future that has already failed.
    public init(error: RemoteError) {
        self.init(.completed(.failure(error)))
    }

    /// A pending future hosted in this process, and the completion to wait on
    /// for whatever outcome the receiver sends to it.
    ///
    /// A receiver that never answers leaves the completion waiting, so add a
    /// timeout where that matters.
    public static func pending() -> (future: AndroidFuture, completion: Completion) {
        let completion = Completion()
        return (AndroidFuture(.pending(completion.receiver)), completion)
    }

    /// The outcome, or `nil` while pending.
    public var result: Result<Bundle.Value, RemoteError>? {
        if case let .completed(result) = state { return result }
        return nil
    }

    /// Send `value` to a pending future's origin.
    ///
    /// The call is one-way, as in Java: it returns once sent.
    public func complete(_ value: Bundle.Value) async throws {
        try await send(AndroidFuture(value: value))
    }

    /// Send a failure to a pending future's origin.
    public func fail(_ error: RemoteError) async throws {
        try await send(AndroidFuture(error: error))
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard try reader.readBool() else {
            guard let binder = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
            self.init(.pending(binder))
            return
        }
        if try reader.readBool() {
            guard let error = try RemoteError.read(from: &reader) else { throw ParcelError.invalidLength(-1) }
            self.init(error: error)
        } else {
            self.init(value: try Bundle.Value(from: &reader))
        }
    }

    public func write(to parcel: inout Parcel) throws {
        switch state {
        case let .pending(binder):
            parcel.append(Int32(0))
            parcel.appendStrongBinder(binder)
        case let .completed(.success(value)):
            parcel.append(Int32(1))
            parcel.append(Int32(0))
            try value.write(to: &parcel)
        case let .completed(.failure(error)):
            parcel.append(Int32(1))
            parcel.append(Int32(1))
            RemoteError.write(error, to: &parcel)
        }
    }

    /// `com.android.internal.infra.IAndroidFuture`.
    public static let descriptor = "com.android.internal.infra.IAndroidFuture"

    /// `complete`, the interface's only transaction.
    static let completeCode: UInt32 = 1

    private func send(_ outcome: AndroidFuture) async throws {
        guard case let .pending(binder) = state else { throw AndroidFutureError.notPending }
        var request = Parcel()
        request.appendInterfaceToken(Self.descriptor)
        request.append(Int32(1))
        try outcome.write(to: &request)
        _ = try await binder.transact(code: Self.completeCode, data: request, flags: .oneWay)
    }
}

/// Why an ``AndroidFuture`` could not be used.
public enum AndroidFutureError: Error, Equatable, Sendable {

    /// Only a pending future can be completed.
    case notPending

    /// The future failed with a framework exception written as a parcelable,
    /// which cannot be read without its type.
    case parcelableException
}

// MARK: - Completion

public extension AndroidFuture {

    /// The receiving end of a future created with ``AndroidFuture/pending()``.
    final class Completion: Sendable {

        fileprivate let receiver: Receiver

        fileprivate init() {
            self.receiver = Receiver()
        }

        /// The outcome, once the receiver sends it. Throws the
        /// ``RemoteError`` the future failed with.
        public var value: Bundle.Value {
            get async throws {
                try await withCheckedThrowingContinuation { continuation in
                    receiver.wait(continuation)
                }
            }
        }

        /// The outcome if it has arrived, without waiting.
        public var result: Result<Bundle.Value, RemoteError>? {
            receiver.state.withLock { $0.result }
        }
    }
}

private extension AndroidFuture {

    /// The `IAndroidFuture` hosted for a pending future. Like Java's, it keeps
    /// the first outcome and ignores any later one.
    final class Receiver: BinderStub, @unchecked Sendable {

        struct State {
            var result: Result<Bundle.Value, RemoteError>?
            var waiting: [CheckedContinuation<Bundle.Value, any Error>] = []
        }

        let state = Mutex(State())

        init() {
            super.init(descriptor: AndroidFuture.descriptor)
        }

        func wait(_ continuation: CheckedContinuation<Bundle.Value, any Error>) {
            let result = state.withLock { state -> Result<Bundle.Value, RemoteError>? in
                if state.result == nil { state.waiting.append(continuation) }
                return state.result
            }
            if let result { continuation.resume(with: result.mapError { $0 }) }
        }

        func finish(_ result: Result<Bundle.Value, RemoteError>) {
            let waiting = state.withLock { state -> [CheckedContinuation<Bundle.Value, any Error>] in
                guard state.result == nil else { return [] }
                state.result = result
                defer { state.waiting = [] }
                return state.waiting
            }
            for continuation in waiting { continuation.resume(with: result.mapError { $0 }) }
        }

        override func onTransact(
            code: UInt32, data: inout Parcel.Reader, reply: inout Parcel, flags: TransactionFlags
        ) async throws -> Bool {
            guard code == AndroidFuture.completeCode else {
                return try await super.onTransact(code: code, data: &data, reply: &reply, flags: flags)
            }
            try data.enforceInterface(AndroidFuture.descriptor)
            guard try data.readInt32() != 0, let result = try AndroidFuture(from: &data).result else {
                throw ParcelError.invalidLength(-1)
            }
            finish(result)
            return true
        }
    }
}

// MARK: - Remote error

public extension AndroidFuture {

    /// A Java exception a future failed with, as `AndroidFuture.writeThrowable`
    /// writes it: the class name, message and the first five stack frames as
    /// `String16`s, then the cause in the same form.
    struct RemoteError: Error, Equatable, Sendable {

        /// The Java class, such as `"java.lang.IllegalStateException"`.
        public var className: String

        /// The exception's message.
        public var message: String?

        /// Up to five `\tat …` lines.
        public var stackTrace: String

        private var causes: [RemoteError]

        public init(className: String, message: String?, stackTrace: String = "", cause: RemoteError? = nil) {
            self.className = className
            self.message = message
            self.stackTrace = stackTrace
            self.causes = cause.map { [$0] } ?? []
        }

        /// The exception that caused this one.
        public var cause: RemoteError? {
            get { causes.first }
            set { causes = newValue.map { [$0] } ?? [] }
        }

        static func read(from reader: inout Parcel.Reader) throws -> RemoteError? {
            guard try reader.readBool() else { return nil }
            guard try !reader.readBool() else { throw AndroidFutureError.parcelableException }
            guard let className = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            let message = try reader.readString()
            let stackTrace = try reader.readString() ?? ""
            return RemoteError(
                className: className, message: message, stackTrace: stackTrace,
                cause: try Nesting.deeper(&reader) { try read(from: &$0) }
            )
        }

        static func write(_ error: RemoteError?, to parcel: inout Parcel) {
            guard let error else {
                parcel.append(Int32(0))
                return
            }
            parcel.append(Int32(1))
            parcel.append(Int32(0))  // not a framework parcelable
            parcel.append(error.className)
            if let message = error.message { parcel.append(message) } else { parcel.appendNullString() }
            parcel.append(error.stackTrace)
            write(error.cause, to: &parcel)
        }
    }
}
