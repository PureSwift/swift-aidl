import Binder
import SystemPackage
import Testing
@testable import AndroidFramework

/// Sound trigger and hotword parcelables against their Java `writeToParcel`
/// layouts.
@Suite struct SoundTriggerTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease = .android16, expected: (inout Parcel) throws -> Void
    ) throws {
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

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static let uuid = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)
    private static let uuidString = "00000000-0000-0001-0000-000000000002"

    private static let extra = SoundTrigger.KeyphraseRecognitionExtra(
        id: 4, recognitionModes: 1, coarseConfidenceLevel: 70,
        confidenceLevels: [SoundTrigger.ConfidenceLevel(userId: 10, confidenceLevel: 80)]
    )

    /// One present ``extra`` in a typed array.
    private static let extras: [Int32] = [1, 1, 4, 1, 70, 1, 1, 10, 80]

    @Test func modelParamRange() throws {
        try Self.check(SoundTrigger.ModelParamRange(start: -5, end: 5)) { Self.ints([-5, 5], to: &$0) }
    }

    @Test func moduleProperties() throws {
        let properties = SoundTrigger.ModuleProperties(
            id: 1, implementor: "Example", description: "Engine", uuid: Self.uuid, version: 2,
            supportedModelArchitecture: "arch", maxSoundModels: 3, maxKeyphrases: 4, maxUsers: 5, recognitionModes: 6,
            supportsCaptureTransition: true, maxBufferMillis: 7, powerConsumptionMilliwatts: 8,
            returnsTriggerInEvent: true, audioCapabilities: 3
        )
        for release: AndroidRelease in [.android11, .android16] {
            try Self.check(properties, on: release) {
                $0.append(Int32(1)); $0.append("Example"); $0.append("Engine"); $0.append(Self.uuidString)
                $0.append(Int32(2)); $0.append("arch"); Self.ints([3, 4, 5, 6, 1, 7, 0, 8, 1, 3], to: &$0)
            }
        }
    }

    @Test func soundModels() throws {
        let keyphrase = SoundTrigger.Keyphrase(id: 4, recognitionModes: 1, locale: "en-US", text: "hello", users: [10, 11])
        let model = SoundTrigger.KeyphraseSoundModel(
            uuid: Self.uuid, vendorUuid: Self.uuid, data: [1, 2, 3, 4, 5], keyphrases: [keyphrase], version: 9
        )
        try Self.check(model) {
            $0.append(Self.uuidString); $0.append(Int32(36)); $0.append(Self.uuidString)
            Self.ints([9, 5, 0], to: &$0); $0.appendRaw([1, 2, 3, 4, 5])
            Self.ints([1, 1, 4, 1], to: &$0); $0.append("en-US"); $0.append("hello")
            Self.ints([2, 2, 10, 11], to: &$0)
        }
        // The generic model has its version last.
        try Self.check(SoundTrigger.GenericSoundModel(uuid: Self.uuid, data: [1], version: 9)) {
            $0.append(Self.uuidString); Self.ints([-1, 1, 0], to: &$0); $0.appendRaw([1]); $0.append(Int32(9))
        }
    }

    @Test func keyphraseWithoutUsers() throws {
        try Self.check(SoundTrigger.Keyphrase(id: 4, recognitionModes: 1, locale: "en", text: nil)) {
            Self.ints([4, 1], to: &$0); $0.append("en"); $0.appendNullString(); $0.append(Int32(-1))
        }
        var parcel = Parcel()
        Self.ints([4, 1], to: &parcel)
        parcel.append("en"); parcel.append("hello")
        Self.ints([2, 1, 10], to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(2)) { try SoundTrigger.Keyphrase(from: &reader) }
    }

    @Test func recognitionConfigAcrossReleases() throws {
        let config = SoundTrigger.RecognitionConfig(
            isCaptureRequested: true, keyphrases: [Self.extra], data: [1, 2, 3, 4, 5], audioCapabilities: 2
        )
        for release: AndroidRelease in [.android11, .android15] {
            try Self.check(config, on: release) {
                Self.ints([1, 0] + Self.extras + [5, 0], to: &$0); $0.appendRaw([1, 2, 3, 4, 5]); $0.append(Int32(2))
            }
        }
        try Self.check(config, on: .android16) {
            Self.ints([1, 0] + Self.extras, to: &$0); $0.append(bytes: [1, 2, 3, 4, 5]); $0.append(Int32(2))
        }
    }

    @Test func recognitionEventsAcrossReleases() throws {
        var event = SoundTrigger.RecognitionEvent(status: 0, soundModelHandle: 1)
        event.isCaptureAvailable = true
        event.captureSession = 2
        event.captureDelayMillis = 3
        event.capturePreambleMillis = 4
        event.isTriggerInData = true
        event.captureFormat = .init(sampleRate: 16_000)
        event.data = [9, 8]
        func appendHead(to parcel: inout Parcel) {
            Self.ints([0, 1, 1, 2, 3, 4, 1, 1, 16_000, 2, 16, 2, 0], to: &parcel); parcel.appendRaw([9, 8])
        }
        func check(on release: AndroidRelease, tail: (inout Parcel) -> Void) throws {
            try Self.check(SoundTrigger.GenericRecognitionEvent(event), on: release) { appendHead(to: &$0); tail(&$0) }
            try Self.check(SoundTrigger.KeyphraseRecognitionEvent(event, keyphraseExtras: [Self.extra]), on: release) {
                appendHead(to: &$0); tail(&$0); Self.ints(Self.extras, to: &$0)
            }
        }
        try check(on: .android11) { _ in }
        try check(on: .android12) { _ in }
        event.isRecognitionStillActive = true
        try check(on: .android13) { $0.append(Int32(1)) }
        let token = BinderStub(descriptor: "token")
        event.halEventReceivedMillis = 500
        event.token = BinderToken(token)
        for release: AndroidRelease in [.android14, .android16] {
            try check(on: release) { $0.append(Int32(1)); $0.append(Int64(500)); $0.appendStrongBinder(token) }
        }
    }

    @Test func recognitionEventWithoutFormat() throws {
        try Self.check(SoundTrigger.RecognitionEvent(status: 1, soundModelHandle: 2), on: .android11) {
            Self.ints([1, 2, 0, 0, 0, 0, 0, 0, 0, 0], to: &$0)
        }
    }

    @Test func audioFormatMarksWhatIsSet() throws {
        try Self.check(AudioFormat(encoding: 2, sampleRate: 16_000, channelMask: 16)) {
            Self.ints([7, 2, 16_000, 16, 0], to: &$0)
        }
        try Self.check(AudioFormat(sampleRate: 0, channelIndexMask: 3)) { Self.ints([10, 0, 0, 0, 3], to: &$0) }
    }

    @Test func soundTriggerFailure() throws {
        try Self.check(SoundTriggerFailure(errorCode: 1, errorMessage: "died")) {
            $0.append(Int32(1)); $0.appendString8("died")
        }
    }

    @Test func hotwordAudioStream() throws {
        let stream = ParcelFileDescriptor(.standardOutput)
        let format = AudioFormat(sampleRate: 16_000)
        let metadata = PersistableBundle(["key": .int(1)])
        let audio = HotwordAudioStream(
            audioFormat: format, audioStream: stream, timestamp: AudioTimestamp(framePosition: 5, nanoTime: 6),
            metadata: metadata, initialAudio: [7]
        )
        func expect(flags: Int32, timestamp: Bool) -> (inout Parcel) throws -> Void {
            {
                Self.ints([flags, 1], to: &$0); try format.write(to: &$0)
                $0.append(Int32(1)); try stream.write(to: &$0)
                if timestamp { $0.append(Int32(1)); $0.append(Int64(5)); $0.append(Int64(6)) }
                $0.append(Int32(1)); try metadata.write(to: &$0); $0.append(bytes: [7])
            }
        }
        try Self.check(audio, expected: expect(flags: 4, timestamp: true))
        var plain = audio
        plain.timestamp = nil
        try Self.check(plain, on: .android14, expected: expect(flags: 0, timestamp: false))
    }

    @Test func hotwordDetectedResultAcrossReleases() throws {
        let extras = PersistableBundle(["key": .int(1)])
        var result = HotwordDetectedResult()
        result.isHotwordDetectionPersonalized = true
        result.confidenceLevel = 5
        result.mediaSyncEvent = MediaSyncEvent(type: 100, audioSessionId: 7)
        result.hotwordOffsetMillis = 10
        result.hotwordDurationMillis = 11
        result.audioChannel = 1
        result.score = 12
        result.personalizedScore = 13
        result.hotwordPhraseId = 14
        result.extras = extras
        let body: [Int32] = [5, 1, 100, 7, 10, 11, 1, 12, 13, 14]
        for release: AndroidRelease in [.android12, .android13] {
            try Self.check(result, on: release) {
                Self.ints([0x22] + body + [1], to: &$0); try extras.write(to: &$0)
            }
        }
        let stream = HotwordAudioStream(audioFormat: AudioFormat(), audioStream: ParcelFileDescriptor(.standardOutput))
        result.audioStreams = [stream]
        result.backgroundAudioPower = 20
        func appendTail(to parcel: inout Parcel) throws {
            parcel.append(Int32(1)); parcel.append("android.service.voice.HotwordAudioStream")
            try stream.write(to: &parcel)
            parcel.append(Int32(1)); try extras.write(to: &parcel); parcel.append(Int32(20))
        }
        try Self.check(result, on: .android14) { Self.ints([0x22] + body, to: &$0); try appendTail(to: &$0) }
        result.speakerId = 3
        for release: AndroidRelease in [.android15, .android16] {
            try Self.check(result, on: release) { Self.ints([0x44, 3] + body, to: &$0); try appendTail(to: &$0) }
        }
    }

    @Test func hotwordDetectedResultWithoutMediaSyncEvent() throws {
        let result = HotwordDetectedResult()
        try Self.check(result, on: .android12) {
            Self.ints([0, 0, -1, 0, -1, 0, 0, 0, 1], to: &$0); try PersistableBundle().write(to: &$0)
        }
    }
}
