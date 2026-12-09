import Binder

/// `com.android.internal.inputmethod.InputConnectionCommandHeader`: the
/// header the input method framework sends with each `IRemoteInputConnection`
/// call.
///
/// Matches `InputConnectionCommandHeader.writeToParcel`: the session id as an
/// `int32`.
public struct InputConnectionCommandHeader: BinderParcelable, Hashable, Sendable {

    /// The input connection session the call belongs to.
    public var sessionID: Int32

    public init(sessionID: Int32) {
        self.sessionID = sessionID
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.sessionID = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sessionID)
    }
}
