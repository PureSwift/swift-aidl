import Binder
import Testing
@testable import AndroidFramework

/// IMS User Capability Exchange (UCE) parcelables against their Java
/// `writeToParcel` layouts.
@Suite struct UceTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on releases: [AndroidRelease] = [.android11, .android16],
        expected: (inout Parcel) throws -> Void
    ) throws {
        for release in releases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel()
                try expected(&expectedParcel)
                var parcel = Parcel()
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)")
                var reader = parcel.reader()
                #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
                #expect(reader.isAtEnd)
            }
        }
    }

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static let common = "com.android.ims.internal.uce.common."
    private static let options = "com.android.ims.internal.uce.options."
    private static let presence = "com.android.ims.internal.uce.presence."

    private static var capInfo: CapInfo {
        var info = CapInfo()
        info.isImSupported = true
        info.extensions = ["a", nil]
        info.capabilityTimestamp = 5
        return info
    }

    @Test func uceLong() throws {
        try Self.check(UceLong(uceLong: 5, clientId: 6)) { $0.append(Int64(5)); $0.append(Int32(6)) }
    }

    /// Each flag has its own place, in Java's order.
    @Test func capInfoFlagOrder() throws {
        let flags: [WritableKeyPath<CapInfo, Bool>] = [
            \.isImSupported, \.isFtSupported, \.isFtThumbSupported, \.isFtSnFSupported, \.isFtHttpSupported,
            \.isImageSharingSupported, \.isVsDuringCSSupported, \.isVsSupported, \.isSpSupported,
            \.isCdViaPresenceSupported, \.isIpVoiceSupported, \.isIpVideoSupported, \.isGeoPullFtSupported,
            \.isGeoPullSupported, \.isGeoPushSupported, \.isSmSupported, \.isFullSnFGroupChatSupported,
            \.isGeoSmsSupported, \.isCallComposerSupported, \.isPostCallSupported, \.isSharedMapSupported,
            \.isSharedSketchSupported, \.isChatbotSupported, \.isChatbotRoleSupported, \.isSmChatbotSupported,
            \.isMmtelCallComposerSupported, \.isRcsIpVoiceCallSupported, \.isRcsIpVideoCallSupported,
            \.isRcsIpVideoOnlyCallSupported,
        ]
        for (index, flag) in flags.enumerated() {
            var info = CapInfo()
            info[keyPath: flag] = true
            try Self.check(info, on: [.android11]) {
                Self.ints(flags.indices.map { $0 == index ? 1 : 0 }, to: &$0)
                Self.ints([10] + Array(repeating: -1, count: 10), to: &$0); $0.append(Int64(0))
            }
        }
    }

    @Test func capInfoAcrossReleases() throws {
        var info = Self.capInfo
        func appendHead(to parcel: inout Parcel) {
            Self.ints([1] + Array(repeating: 0, count: 28) + [2], to: &parcel)
            parcel.append("a"); parcel.appendNullString(); parcel.append(Int64(5))
        }
        try Self.check(info, on: [.android11]) { appendHead(to: &$0) }
        info.capabilities = ["key": "value"]
        try Self.check(info, on: [.android12, .android16]) {
            appendHead(to: &$0); try $0.appendBundle(Bundle(["key": .string("value")]))
        }
    }

    @Test func optionsTypes() throws {
        try Self.check(OptionsCapInfo(sdp: "v=0", capInfo: Self.capInfo)) {
            $0.append("v=0"); $0.append(Self.common + "CapInfo"); try Self.capInfo.write(to: &$0)
        }
        let status = OptionsCmdStatus(userData: 1, cmdId: .getVersion, status: .notFound, capInfo: Self.capInfo)
        try Self.check(status) {
            $0.append(Int32(1)); $0.append(Self.options + "OptionsCmdId"); $0.append(Int32(5))
            $0.append(Self.common + "StatusCode"); $0.append(Int32(11))
            $0.append(Self.common + "CapInfo"); try Self.capInfo.write(to: &$0)
        }
    }

    @Test func sipResponsesAcrossReleases() throws {
        func expect(_ name: String, header: String?) -> (inout Parcel) throws -> Void {
            {
                Self.ints([1, 200], to: &$0); $0.append("OK"); $0.append(name); Self.ints([2, 3], to: &$0)
                if let header { $0.append(header) }
            }
        }
        var presence = PresSipResponse(
            requestId: 1, sipResponseCode: 200, reasonPhrase: "OK", cmdId: .getContactCapabilities, retryAfter: 3
        )
        var options = OptionsSipResponse(
            requestId: 1, sipResponseCode: 200, reasonPhrase: "OK", cmdId: .getContactCapabilities, retryAfter: 3
        )
        try Self.check(presence, on: [.android11], expected: expect(Self.presence + "PresCmdId", header: nil))
        try Self.check(options, on: [.android11], expected: expect(Self.options + "OptionsCmdId", header: nil))
        presence.reasonHeader = "why"
        options.reasonHeader = "why"
        let later: [AndroidRelease] = [.android12, .android16]
        try Self.check(presence, on: later, expected: expect(Self.presence + "PresCmdId", header: "why"))
        try Self.check(options, on: later, expected: expect(Self.options + "OptionsCmdId", header: "why"))
    }

    @Test func presenceRequests() throws {
        try Self.check(PresCapInfo(contactUri: "sip:a", capInfo: Self.capInfo)) {
            $0.append("sip:a"); $0.append(Self.common + "CapInfo"); try Self.capInfo.write(to: &$0)
        }
        try Self.check(PresCmdStatus(userData: 1, requestId: 2, cmdId: .setNewFeatureTag, status: .failure)) {
            Self.ints([1, 2], to: &$0); $0.append(Self.presence + "PresCmdId"); $0.append(Int32(4))
            $0.append(Self.common + "StatusCode"); $0.append(Int32(1))
        }
        try Self.check(PresPublishTriggerType.moveToNR5GVoPSEnabled) { $0.append(Int32(11)) }
        let service = PresServiceInfo(
            serviceId: "id", serviceDescription: "description", serviceVersion: "1.0", mediaCapability: 2
        )
        try Self.check(service) {
            $0.append("id"); $0.append("description"); $0.append("1.0"); $0.append(Int32(2))
        }
    }

    @Test func presenceListInfo() throws {
        let info = PresRlmiInfo(
            uri: "sip:list", version: 1, isFullState: true, listName: "list", requestId: 2, subscriptionState: .terminated,
            subscriptionExpireTime: 3, subscriptionTerminatedReason: "timeout"
        )
        try Self.check(info) {
            $0.append("sip:list"); Self.ints([1, 1], to: &$0); $0.append("list"); $0.append(Int32(2))
            $0.append(Self.presence + "PresSubscriptionState"); Self.ints([2, 3], to: &$0); $0.append("timeout")
        }
    }

    @Test func presenceListContactsAcrossReleases() throws {
        func contact(version: String) -> PresResInfo {
            let tuple = PresTupleInfo(featureTag: "tag", contactUri: "sip:a", timestamp: "now", version: version)
            let instance = PresResInstanceInfo(id: "1", reason: "why", state: 2, presentityUri: "sip:b", tuples: [tuple])
            return PresResInfo(uri: "sip:a", displayName: "A", instanceInfo: instance)
        }
        func appendHead(to parcel: inout Parcel) {
            parcel.append("sip:a"); parcel.append("A"); parcel.append(Self.presence + "PresResInstanceInfo")
            parcel.append("1"); parcel.append("why"); parcel.append(Int32(2)); parcel.append("sip:b")
            parcel.append(Int32(1)); parcel.append(Self.presence + "PresTupleInfo")
            parcel.append("tag"); parcel.append("sip:a"); parcel.append("now")
        }
        try Self.check(contact(version: ""), on: [.android11]) { appendHead(to: &$0) }
        try Self.check(contact(version: "1.0"), on: [.android12, .android16]) { appendHead(to: &$0); $0.append("1.0") }
    }
}
