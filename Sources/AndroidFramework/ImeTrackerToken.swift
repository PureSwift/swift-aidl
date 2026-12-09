import Binder

/// `android.view.inputmethod.ImeTracker`, as a namespace for its parcelable
/// nested types.
public enum ImeTracker {

    /// `ImeTracker.Token`: tracks one request to show or hide the input
    /// method across processes.
    ///
    /// Matches `Token.writeToParcel`: a binder identifying the request, then a
    /// tag for logging as a UTF-8 `String8`.
    public struct Token: BinderParcelable, Sendable {

        /// Identifies the request.
        public var binder: any IBinder

        /// Names the request in logs.
        public var tag: String

        public init(binder: any IBinder, tag: String) {
            self.binder = binder
            self.tag = tag
        }

        public init(from reader: inout Parcel.Reader) throws {
            guard let binder = try reader.readStrongBinder(), let tag = try reader.readString8() else {
                throw ParcelError.invalidLength(-1)
            }
            self.binder = binder
            self.tag = tag
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendStrongBinder(binder)
            parcel.appendString8(tag)
        }
    }
}

extension ImeTracker.Token: Hashable {

    /// Equal when they hold the same binder object and tag.
    public static func == (lhs: ImeTracker.Token, rhs: ImeTracker.Token) -> Bool {
        lhs.binder === rhs.binder && lhs.tag == rhs.tag
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(binder))
        hasher.combine(tag)
    }
}
