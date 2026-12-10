import Binder

/// `android.os.ResultReceiver`: a callback another process can send result
/// codes and data to.
///
/// Matches `ResultReceiver.writeToParcel`: the binder of a
/// `com.android.internal.os.IResultReceiver`, the one-way interface whose only
/// method is `send(int resultCode, in Bundle resultData)`.
///
/// To receive results, create one with a handler, which hosts the receiver in
/// this process. To deliver a result to a receiver that arrived from another
/// process, call ``send(_:_:)``.
public struct ResultReceiver: BinderParcelable, Sendable {

    /// The `IResultReceiver` binder.
    public var binder: any IBinder

    public init(binder: any IBinder) {
        self.binder = binder
    }

    /// A receiver hosted in this process that runs `handler` with each result
    /// code and data sent to it.
    public init(_ handler: @escaping @Sendable (Int32, Bundle?) async -> Void) {
        self.init(binder: Handler(handler))
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let binder = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.binder = binder
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(binder)
    }

    /// Send a result, as Java's `send` does. The call is one-way: it returns
    /// once the result is sent, not when the receiver has handled it.
    public func send(_ resultCode: Int32, _ resultData: Bundle?) async throws {
        var request = Parcel()
        request.appendInterfaceToken(Self.descriptor)
        request.append(resultCode)
        if let resultData {
            request.append(Int32(1))
            try resultData.write(to: &request)
        } else {
            request.append(Int32(0))
        }
        _ = try await binder.transact(code: Self.sendCode, data: request, flags: .oneWay)
    }

    /// `com.android.internal.os.IResultReceiver`.
    public static let descriptor = "com.android.internal.os.IResultReceiver"

    /// `send`, the interface's first transaction.
    static let sendCode: UInt32 = 1
}

extension ResultReceiver: Hashable {

    /// Equal when they hold the same binder object.
    public static func == (lhs: ResultReceiver, rhs: ResultReceiver) -> Bool {
        lhs.binder === rhs.binder
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(binder))
    }
}

private extension ResultReceiver {

    /// The `IResultReceiver` implementation behind a handler.
    final class Handler: BinderStub, @unchecked Sendable {

        let handler: @Sendable (Int32, Bundle?) async -> Void

        init(_ handler: @escaping @Sendable (Int32, Bundle?) async -> Void) {
            self.handler = handler
            super.init(descriptor: ResultReceiver.descriptor)
        }

        override func onTransact(
            code: UInt32, data: inout Parcel.Reader, reply: inout Parcel, flags: TransactionFlags
        ) async throws -> Bool {
            guard code == ResultReceiver.sendCode else {
                return try await super.onTransact(code: code, data: &data, reply: &reply, flags: flags)
            }
            try data.enforceInterface(ResultReceiver.descriptor)
            let resultCode = try data.readInt32()
            let resultData = try data.readInt32() != 0 ? try Bundle(from: &data) : nil
            await handler(resultCode, resultData)
            return true
        }
    }
}
