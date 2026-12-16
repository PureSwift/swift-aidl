import Binder

/// `android.window.DisplayAreaAppearedInfo`: a display area, with the surface
/// to control it by.
///
/// Matches `DisplayAreaAppearedInfo.writeToParcel`, unchanged from Android
/// 12, which added it, through 16.
public struct DisplayAreaAppearedInfo: BinderParcelable, Equatable, Sendable {

    public var displayAreaInfo: DisplayAreaInfo?
    public var leash: SurfaceControl?

    public init(displayAreaInfo: DisplayAreaInfo?, leash: SurfaceControl?) {
        self.displayAreaInfo = displayAreaInfo
        self.leash = leash
    }

    public init(from reader: inout Parcel.Reader) throws {
        displayAreaInfo = try reader.readPresent(DisplayAreaInfo.self)
        leash = try reader.readPresent(SurfaceControl.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(displayAreaInfo)
        try parcel.appendPresent(leash)
    }
}
