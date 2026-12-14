import Binder

/// `android.app.prediction.AppPredictionContext`: what an app prediction
/// session is for.
///
/// Matches `AppPredictionContext.writeToParcel`, unchanged from Android 11
/// through 16: the surface as a string, the target count as an `int32`, the
/// package as a string, then the extras as a ``Bundle``.
public struct AppPredictionContext: BinderParcelable, Equatable, Sendable {

    /// Where the predictions show, such as `"home"`.
    public var uiSurface: String?
    public var predictedTargetCount: Int32
    public var packageName: String?
    public var extras: Bundle?

    public init(uiSurface: String?, predictedTargetCount: Int32, packageName: String?, extras: Bundle? = nil) {
        self.uiSurface = uiSurface
        self.predictedTargetCount = predictedTargetCount
        self.packageName = packageName
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        uiSurface = try reader.readString()
        predictedTargetCount = try reader.readInt32()
        packageName = try reader.readString()
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(uiSurface)
        parcel.append(predictedTargetCount)
        parcel.appendOptionalString(packageName)
        try parcel.appendBundle(extras)
    }
}
