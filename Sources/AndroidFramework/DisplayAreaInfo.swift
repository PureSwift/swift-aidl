import Binder

/// `android.window.DisplayAreaInfo`: a display area, a part of a display's
/// window hierarchy that can be organized as one.
///
/// Matches `DisplayAreaInfo.writeToParcel` for ``AndroidRelease/current``: the
/// token, configuration, display and feature; Android 12L adds the root display
/// area.
public struct DisplayAreaInfo: BinderParcelable, Equatable, Sendable {

    public var token: WindowContainerToken
    public var configuration = Configuration()
    public var displayId: Int32

    /// `DisplayAreaOrganizer.FEATURE_*`.
    public var featureId: Int32

    /// The feature ID of the root area this is in, or `-1` when undefined.
    /// Android 12L added it.
    public var rootDisplayAreaId: Int32 = -1

    public init(token: WindowContainerToken, displayId: Int32, featureId: Int32) {
        self.token = token
        self.displayId = displayId
        self.featureId = featureId
    }

    public init(from reader: inout Parcel.Reader) throws {
        token = try WindowContainerToken(from: &reader)
        configuration = try Configuration(from: &reader)
        displayId = try reader.readInt32()
        featureId = try reader.readInt32()
        if AndroidRelease.current >= .android12L { rootDisplayAreaId = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        try token.write(to: &parcel)
        try configuration.write(to: &parcel)
        parcel.append(displayId)
        parcel.append(featureId)
        if AndroidRelease.current >= .android12L { parcel.append(rootDisplayAreaId) }
    }
}
