import Binder

/// `com.android.ims.internal.uce.common.CapInfo`: what an IMS device can do,
/// for User Capability Exchange (UCE).
///
/// Matches `CapInfo.writeToParcel` for ``AndroidRelease/current``: the flags
/// in the order of the properties as an `int32` each, the extensions as a
/// string array, then the time as an `int64`. Android 12 adds
/// ``capabilities`` as a `Bundle` of strings.
public struct CapInfo: BinderParcelable, Hashable, Sendable {

    /// IM sessions.
    public var isImSupported = false

    /// File transfer.
    public var isFtSupported = false

    /// File transfer thumbnails.
    public var isFtThumbSupported = false

    /// File transfer with store and forward.
    public var isFtSnFSupported = false

    /// File transfer over HTTP.
    public var isFtHttpSupported = false

    /// Image sharing; `mIsSupported` in Java.
    public var isImageSharingSupported = false

    /// Video sharing during a circuit-switched call (IR-74).
    public var isVsDuringCSSupported = false

    /// Video sharing outside of a voice call (IR-84).
    public var isVsSupported = false

    /// Social presence.
    public var isSpSupported = false

    /// Capability discovery through presence.
    public var isCdViaPresenceSupported = false

    /// IP voice calls (IR-92, IR-58).
    public var isIpVoiceSupported = false

    /// IP video calls (IR-92, IR-58).
    public var isIpVideoSupported = false

    /// Pulling a location with file transfer.
    public var isGeoPullFtSupported = false

    /// Pulling a location.
    public var isGeoPullSupported = false

    /// Pushing a location.
    public var isGeoPushSupported = false

    /// Standalone messages.
    public var isSmSupported = false

    /// Group chat with full store and forward.
    public var isFullSnFGroupChatSupported = false

    /// Pushing a location with SMS.
    public var isGeoSmsSupported = false

    /// The RCS call composer.
    public var isCallComposerSupported = false

    /// RCS post-call notes.
    public var isPostCallSupported = false

    /// Shared maps.
    public var isSharedMapSupported = false

    /// Shared sketches.
    public var isSharedSketchSupported = false

    /// Chatbots.
    public var isChatbotSupported = false

    /// Being a chatbot.
    public var isChatbotRoleSupported = false

    /// Standalone messages with chatbots.
    public var isSmChatbotSupported = false

    /// The MMTEL call composer.
    public var isMmtelCallComposerSupported = false

    /// RCS IP voice calls.
    public var isRcsIpVoiceCallSupported = false

    /// RCS IP video calls.
    public var isRcsIpVideoCallSupported = false

    /// RCS IP calls that are video only.
    public var isRcsIpVideoOnlyCallSupported = false

    /// The supported extensions. Java starts with ten nulls.
    public var extensions: [String?]? = Array(repeating: nil, count: 10)

    /// When the capabilities were learned, to tell when to ask again.
    public var capabilityTimestamp: Int64 = 0

    /// More capabilities, by name. Not written before Android 12.
    public var capabilities: [String: String] = [:]

    public init() {}

    /// The flags in the order they are written. A computed property, as key
    /// paths are not `Sendable`.
    private static var flags: [WritableKeyPath<CapInfo, Bool>] {
        [
            \.isImSupported, \.isFtSupported, \.isFtThumbSupported, \.isFtSnFSupported, \.isFtHttpSupported,
            \.isImageSharingSupported, \.isVsDuringCSSupported, \.isVsSupported, \.isSpSupported,
            \.isCdViaPresenceSupported, \.isIpVoiceSupported, \.isIpVideoSupported, \.isGeoPullFtSupported,
            \.isGeoPullSupported, \.isGeoPushSupported, \.isSmSupported, \.isFullSnFGroupChatSupported,
            \.isGeoSmsSupported, \.isCallComposerSupported, \.isPostCallSupported, \.isSharedMapSupported,
            \.isSharedSketchSupported, \.isChatbotSupported, \.isChatbotRoleSupported, \.isSmChatbotSupported,
            \.isMmtelCallComposerSupported, \.isRcsIpVoiceCallSupported, \.isRcsIpVideoCallSupported,
            \.isRcsIpVideoOnlyCallSupported,
        ]
    }

    public init(from reader: inout Parcel.Reader) throws {
        for flag in Self.flags { self[keyPath: flag] = try reader.readInt32() != 0 }
        extensions = try reader.readStringArray()
        capabilityTimestamp = try reader.readInt64()
        guard AndroidRelease.current >= .android12, let bundle = try reader.readBundle() else { return }
        for (key, value) in bundle.values {
            if case let .string(string) = value { capabilities[key] = string }
        }
    }

    public func write(to parcel: inout Parcel) throws {
        for flag in Self.flags { parcel.append(Int32(self[keyPath: flag] ? 1 : 0)) }
        parcel.appendStringArray(extensions)
        parcel.append(capabilityTimestamp)
        if AndroidRelease.current >= .android12 {
            try parcel.appendBundle(Bundle(capabilities.mapValues { .string($0) }))
        }
    }
}
