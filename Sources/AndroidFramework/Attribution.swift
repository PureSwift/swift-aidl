import Binder

/// `android.content.pm.Attribution`: an attribution tag a package declares,
/// for attributing its data access to parts of the app.
///
/// Matches `Attribution.writeToParcel`: the tag as a `String16`, then the
/// label's string resource.
public struct Attribution: BinderParcelable, Hashable, Sendable {

    public var tag: String
    public var label: Int32

    public init(tag: String, label: Int32) {
        self.tag = tag
        self.label = label
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let tag = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.tag = tag
        self.label = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(tag)
        parcel.append(label)
    }
}
