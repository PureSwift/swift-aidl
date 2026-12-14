import Binder

/// `android.service.voice.VisualQueryDetectedResult`: part of a query the
/// user made while looking at the device. Added in Android 15.
///
/// Matches `VisualQueryDetectedResult.writeToParcel`, the same in Android
/// 15 and 16: the partial query as a string, the speaker id as an `int32`,
/// then the accessibility data as a byte array, which can be null.
public struct VisualQueryDetectedResult: BinderParcelable, Hashable, Sendable {

    public var partialQuery: String?
    public var speakerId: Int32

    /// Detection data for an accessibility service, in a format the two agree on.
    public var accessibilityDetectionData: [UInt8]?

    public init(partialQuery: String?, speakerId: Int32 = 0, accessibilityDetectionData: [UInt8]? = nil) {
        self.partialQuery = partialQuery
        self.speakerId = speakerId
        self.accessibilityDetectionData = accessibilityDetectionData
    }

    public init(from reader: inout Parcel.Reader) throws {
        partialQuery = try reader.readString()
        speakerId = try reader.readInt32()
        accessibilityDetectionData = try reader.readBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(partialQuery)
        parcel.append(speakerId)
        if let accessibilityDetectionData {
            parcel.append(bytes: accessibilityDetectionData)
        } else {
            parcel.appendNullBytes()
        }
    }
}
