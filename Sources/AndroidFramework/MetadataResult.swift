import Binder

/// `android.service.settings.preferences.MetadataResult`: the settings that
/// an app shares, or why there are none.
///
/// Matches `MetadataResult.writeToParcel` on Android 16, which added it.
public struct MetadataResult: BinderParcelable, Equatable, Sendable {

    /// `MetadataResult.RESULT_*`: OK (`0`), unsupported (`1`) or an internal
    /// error (`2`).
    public var resultCode: Int32
    public var metadataList: [SettingsPreferenceMetadata]

    public init(resultCode: Int32, metadataList: [SettingsPreferenceMetadata] = []) {
        self.resultCode = resultCode
        self.metadataList = metadataList
    }

    public init(from reader: inout Parcel.Reader) throws {
        resultCode = try reader.readInt32()
        metadataList = try reader.readTypedArray(SettingsPreferenceMetadata.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(resultCode)
        try parcel.appendTypedArray(metadataList)
    }
}
