import Binder

/// `android.service.settings.preferences.SetValueResult`: whether a setting
/// was changed.
///
/// Matches `SetValueResult.writeToParcel` on Android 16, which added it.
public struct SetValueResult: BinderParcelable, Hashable, Sendable {

    /// `SetValueResult.RESULT_*`: `0` when it worked.
    public var resultCode: Int32

    public init(resultCode: Int32) {
        self.resultCode = resultCode
    }

    public init(from reader: inout Parcel.Reader) throws {
        resultCode = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(resultCode)
    }
}
