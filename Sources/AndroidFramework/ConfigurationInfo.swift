import Binder

/// `android.content.pm.ConfigurationInfo`: device configuration a package
/// requires, from `<uses-configuration>`.
///
/// Matches `ConfigurationInfo.writeToParcel`.
public struct ConfigurationInfo: BinderParcelable, Equatable, Sendable {

    /// `Configuration.TOUCHSCREEN_*`.
    public var reqTouchScreen: Int32 = 0

    /// `Configuration.KEYBOARD_*`.
    public var reqKeyboardType: Int32 = 0

    /// `Configuration.NAVIGATION_*`.
    public var reqNavigation: Int32 = 0

    /// `INPUT_FEATURE_*` bits.
    public var reqInputFeatures: Int32 = 0

    /// The OpenGL ES version, major in the upper 16 bits.
    public var reqGlEsVersion: Int32 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        reqTouchScreen = try reader.readInt32()
        reqKeyboardType = try reader.readInt32()
        reqNavigation = try reader.readInt32()
        reqInputFeatures = try reader.readInt32()
        reqGlEsVersion = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(reqTouchScreen)
        parcel.append(reqKeyboardType)
        parcel.append(reqNavigation)
        parcel.append(reqInputFeatures)
        parcel.append(reqGlEsVersion)
    }
}
