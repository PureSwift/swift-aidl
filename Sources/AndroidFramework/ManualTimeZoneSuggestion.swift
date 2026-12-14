import Binder

/// `android.app.timezonedetector.ManualTimeZoneSuggestion`: a time zone the
/// user picked.
///
/// Matches `ManualTimeZoneSuggestion.writeToParcel`, unchanged from Android
/// 11 through 16: the zone id as a string, then the debug info with
/// `writeList`: a count (`-1` for null), then each as a `VAL_STRING` value.
public struct ManualTimeZoneSuggestion: BinderParcelable, Hashable, Sendable {

    /// Such as `"Europe/London"`.
    public var zoneId: String?
    public var debugInfo: [String]?

    public init(zoneId: String?, debugInfo: [String]? = nil) {
        self.zoneId = zoneId
        self.debugInfo = debugInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        zoneId = try reader.readString()
        debugInfo = try reader.readArray { try Bundle.Value(from: &$0) }?.map {
            guard case let .string(info) = $0 else { throw ManualTimeZoneSuggestionError.nonStringDebugInfo }
            return info
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(zoneId)
        guard let debugInfo else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(debugInfo.count))
        for info in debugInfo { try Bundle.Value.string(info).write(to: &parcel) }
    }
}

/// Errors reading a ``ManualTimeZoneSuggestion``.
public enum ManualTimeZoneSuggestionError: Error, Equatable, Sendable {

    /// Debug info that is not a `String`.
    case nonStringDebugInfo
}
