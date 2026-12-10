import Binder

/// `android.content.pm.FeatureInfo`: a hardware or software feature a package
/// uses, or that a device has.
///
/// Matches `FeatureInfo.writeToParcel`.
public struct FeatureInfo: BinderParcelable, Equatable, Sendable {

    /// The feature's name, or `nil` for an OpenGL ES version requirement.
    public var name: String?

    /// The feature's version, when it has one.
    public var version: Int32 = 0

    /// The OpenGL ES version required, when ``name`` is `nil`.
    public var reqGlEsVersion: Int32 = 0

    /// `FLAG_REQUIRED` (`1`) when the package cannot work without it.
    public var flags: Int32 = 0

    public init(name: String?, version: Int32 = 0, flags: Int32 = 0) {
        self.name = name
        self.version = version
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try reader.readString8()
        version = try reader.readInt32()
        reqGlEsVersion = try reader.readInt32()
        flags = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(name)
        parcel.append(version)
        parcel.append(reqGlEsVersion)
        parcel.append(flags)
    }
}

/// `android.content.pm.FeatureGroupInfo`: features a package needs together.
///
/// Matches `FeatureGroupInfo.writeToParcel`: a typed array of features.
public struct FeatureGroupInfo: BinderParcelable, Equatable, Sendable {

    public var features: [FeatureInfo]?

    public init(_ features: [FeatureInfo]?) {
        self.features = features
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.features = try reader.readTypedArray(FeatureInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendTypedArray(features)
    }
}
