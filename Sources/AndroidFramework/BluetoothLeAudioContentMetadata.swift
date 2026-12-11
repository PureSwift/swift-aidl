import Binder

/// `android.bluetooth.BluetoothLeAudioContentMetadata`: what an LE Audio
/// broadcast is playing. Android 13 added it.
///
/// Matches `BluetoothLeAudioContentMetadata.writeToParcel` for
/// ``AndroidRelease/current``: the program info, the language, then the raw
/// metadata, behind its own length before Android 16.
public struct BluetoothLeAudioContentMetadata: BinderParcelable, Hashable, Sendable {

    public var programInfo: String?

    /// An ISO 639-3 code.
    public var language: String?

    /// The LTV-encoded metadata.
    public var rawMetadata: [UInt8]

    public init(programInfo: String? = nil, language: String? = nil, rawMetadata: [UInt8] = []) {
        self.programInfo = programInfo
        self.language = language
        self.rawMetadata = rawMetadata
    }

    public init(from reader: inout Parcel.Reader) throws {
        let programInfo = try reader.readString()
        let language = try reader.readString()
        let raw = AndroidRelease.current >= .android16 ? try reader.readBytes() : try reader.readLengthAndBytes()
        self.init(programInfo: programInfo, language: language, rawMetadata: raw ?? [])
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(programInfo)
        parcel.appendOptionalString(language)
        if AndroidRelease.current >= .android16 { parcel.append(bytes: rawMetadata) } else { parcel.appendLengthAndBytes(rawMetadata) }
    }
}
