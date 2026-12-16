import Binder

/// `android.app.Vr2dDisplayProperties`: the virtual display that shows
/// ordinary apps in virtual reality.
///
/// Matches `Vr2dDisplayProperties.writeToParcel`, unchanged from Android 11
/// through 16.
public struct Vr2dDisplayProperties: BinderParcelable, Hashable, Sendable {

    /// `FLAG_VIRTUAL_DISPLAY_ENABLED`.
    public static let virtualDisplayEnabledFlag: Int32 = 1

    /// In pixels, as is the height.
    public var width: Int32
    public var height: Int32
    public var dpi: Int32

    /// The flags to set.
    public var addedFlags: Int32

    /// The flags to clear.
    public var removedFlags: Int32

    public init(width: Int32, height: Int32, dpi: Int32, addedFlags: Int32 = 0, removedFlags: Int32 = 0) {
        self.width = width
        self.height = height
        self.dpi = dpi
        self.addedFlags = addedFlags
        self.removedFlags = removedFlags
    }

    public init(from reader: inout Parcel.Reader) throws {
        width = try reader.readInt32()
        height = try reader.readInt32()
        dpi = try reader.readInt32()
        addedFlags = try reader.readInt32()
        removedFlags = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(width)
        parcel.append(height)
        parcel.append(dpi)
        parcel.append(addedFlags)
        parcel.append(removedFlags)
    }
}
