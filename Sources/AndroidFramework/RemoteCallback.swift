import Binder

/// `android.os.RemoteCallback`: a callback another process can send one
/// result to.
///
/// Matches `RemoteCallback.writeToParcel`: the binder of an
/// `android.os.IRemoteCallback`, the one-way interface whose only method is
/// `sendResult(in Bundle)`.
///
/// To receive results, create one with a handler, which hosts the callback in
/// this process. To deliver a result to a callback that arrived from another
/// process, call ``sendResult(_:)``.
public struct RemoteCallback: BinderParcelable, Sendable {

    /// The `IRemoteCallback` binder.
    public var binder: any IBinder

    public init(binder: any IBinder) {
        self.binder = binder
    }

    /// A callback hosted in this process that runs `handler` for each result
    /// sent to it.
    public init(_ handler: @escaping @Sendable (Bundle?) async -> Void) {
        self.init(binder: Handler(handler))
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let binder = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.binder = binder
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(binder)
    }

    /// Send a result, as Java's `sendResult` does. The call is one-way: it
    /// returns once the result is sent, not when the receiver has handled it.
    public func sendResult(_ result: Bundle?) async throws {
        var request = Parcel()
        request.appendInterfaceToken(Self.descriptor)
        if let result {
            request.append(Int32(1))
            try result.write(to: &request)
        } else {
            request.append(Int32(0))
        }
        _ = try await binder.transact(code: Self.sendResultCode, data: request, flags: .oneWay)
    }

    /// `android.os.IRemoteCallback`.
    public static let descriptor = "android.os.IRemoteCallback"

    /// `sendResult`, the interface's first transaction.
    static let sendResultCode: UInt32 = 1
}

extension RemoteCallback: Hashable {

    /// Equal when they hold the same binder object.
    public static func == (lhs: RemoteCallback, rhs: RemoteCallback) -> Bool {
        lhs.binder === rhs.binder
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(binder))
    }
}

private extension RemoteCallback {

    /// The `IRemoteCallback` implementation behind a handler.
    final class Handler: BinderStub, @unchecked Sendable {

        let handler: @Sendable (Bundle?) async -> Void

        init(_ handler: @escaping @Sendable (Bundle?) async -> Void) {
            self.handler = handler
            super.init(descriptor: RemoteCallback.descriptor)
        }

        override func onTransact(
            code: UInt32, data: inout Parcel.Reader, reply: inout Parcel, flags: TransactionFlags
        ) async throws -> Bool {
            guard code == RemoteCallback.sendResultCode else {
                return try await super.onTransact(code: code, data: &data, reply: &reply, flags: flags)
            }
            try data.enforceInterface(RemoteCallback.descriptor)
            let result = try data.readInt32() != 0 ? try Bundle(from: &data) : nil
            await handler(result)
            return true
        }
    }
}
