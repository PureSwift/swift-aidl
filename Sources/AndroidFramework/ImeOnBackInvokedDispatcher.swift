import Binder

/// `android.window.ImeOnBackInvokedDispatcher`: how an input method tells the
/// app it types into about its back callbacks.
///
/// Matches `ImeOnBackInvokedDispatcher.writeToParcel`, unchanged from Android
/// 13, which added it, through 16: the receiver as a typed object.
public struct ImeOnBackInvokedDispatcher: BinderParcelable, Sendable {

    /// Takes a result code of `0` to register a callback and `1` to unregister
    /// one. The bundle has its `id` and, to register, its `callback` and
    /// `priority`.
    public var resultReceiver: ResultReceiver?

    public init(resultReceiver: ResultReceiver?) {
        self.resultReceiver = resultReceiver
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(resultReceiver: try reader.readPresent(ResultReceiver.self))
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(resultReceiver)
    }
}

extension ImeOnBackInvokedDispatcher: Equatable {

    /// Equal when they hold the same receiver object.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.resultReceiver?.binder === rhs.resultReceiver?.binder
    }
}
