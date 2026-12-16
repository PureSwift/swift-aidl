import Binder

/// `android.service.settings.preferences.GetValueResult`: a setting's value,
/// or why there is none.
///
/// Matches `GetValueResult.writeToParcel` on Android 16, which added it.
public struct GetValueResult: BinderParcelable, Equatable, Sendable {

    /// `GetValueResult.RESULT_*`: `0` when it worked.
    public var resultCode: Int32
    public var value: SettingsPreferenceValue?

    /// What the setting is, when it is known.
    public var metadata: SettingsPreferenceMetadata?

    public init(
        resultCode: Int32, value: SettingsPreferenceValue? = nil, metadata: SettingsPreferenceMetadata? = nil
    ) {
        self.resultCode = resultCode
        self.value = value
        self.metadata = metadata
    }

    public init(from reader: inout Parcel.Reader) throws {
        resultCode = try reader.readInt32()
        value = try reader.readParcelable(SettingsPreferenceValue.self)
        metadata = try reader.readParcelable(SettingsPreferenceMetadata.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(resultCode)
        try parcel.appendParcelable(value)
        try parcel.appendParcelable(metadata)
    }
}
