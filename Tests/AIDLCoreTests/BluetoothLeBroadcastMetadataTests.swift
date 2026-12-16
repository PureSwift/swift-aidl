@testable import AndroidFramework
import Binder
import Testing

/// `BluetoothLeBroadcastMetadata` and the types inside it, as their Java
/// `writeToParcel` writes them.
@Suite struct BluetoothLeBroadcastMetadataTests {

    private static let releases = AndroidRelease.allCases.filter { $0 >= .android13 }

    private static func codecConfig(_ release: AndroidRelease, location: Int64) -> BluetoothLeAudioCodecConfigMetadata {
        var config = BluetoothLeAudioCodecConfigMetadata(audioLocation: location, rawMetadata: [0x02, 0x01, 0x05])
        if release >= .android14 {
            config.sampleRate = 0x40
            config.frameDuration = 1
            config.octetsPerFrame = 100
        }
        return config
    }

    /// The bytes as Java writes them, spelled out field by field.
    private static func appendCodecConfig(_ release: AndroidRelease, location: Int64, to p: inout Parcel) {
        p.append(location)
        if release < .android16 { p.append(Int32(3)) }  // the extra length
        p.append(bytes: [0x02, 0x01, 0x05])
        if release >= .android14 { p.append(Int32(0x40)); p.append(Int32(1)); p.append(Int32(100)) }
    }

    private static func appendContent(_ release: AndroidRelease, to p: inout Parcel) {
        p.append("News"); p.append("eng")
        if release < .android16 { p.append(Int32(2)) }
        p.append(bytes: [0x03, 0x04])
    }

    private static func metadata(_ release: AndroidRelease) -> BluetoothLeBroadcastMetadata {
        var metadata = BluetoothLeBroadcastMetadata(
            // Android 13 does not write the device's own address type.
            sourceDevice: BluetoothDevice(
                address: "00:11:22:33:44:55", addressType: release >= .android14 ? .random : .public),
            sourceAddressType: 1, broadcastId: 0x123456
        )
        metadata.sourceAdvertisingSid = 2
        metadata.paSyncInterval = 0xFFFF
        metadata.isEncrypted = true
        metadata.broadcastCode = Array("password".utf8)
        metadata.presentationDelayMicros = 40000
        metadata.subgroups = [BluetoothLeBroadcastSubgroup(
            codecId: 0x06, codecSpecificConfig: codecConfig(release, location: 3),
            contentMetadata: BluetoothLeAudioContentMetadata(programInfo: "News", language: "eng", rawMetadata: [0x03, 0x04]),
            channels: [BluetoothLeBroadcastChannel(isSelected: true, channelIndex: 1, codecMetadata: codecConfig(release, location: 1))]
        )]
        if release >= .android14 {
            metadata.isPublicBroadcast = true
            metadata.broadcastName = "Gate 12"
            metadata.audioConfigQuality = 2
        }
        if release >= .android15 { metadata.rssi = -60 }
        return metadata
    }

    @Test(arguments: releases)
    func matchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var e = Parcel()
            e.append(Int32(1))  // source address type
            e.append(Int32(1)); e.append(Int32(1))  // both device markers
            e.append("00:11:22:33:44:55")
            if release >= .android14 { e.append(Int32(1)) }
            e.append(Int32(2)); e.append(Int32(0x123456)); e.append(Int32(0xFFFF)); e.append(true)
            e.append(Int32(8)); e.append(bytes: Array("password".utf8))  // the code's length, twice
            e.append(Int32(40000))
            e.append(Int32(1)); e.append(Int32(1))  // one subgroup
            e.append(Int64(0x06))
            e.append(Int32(1)); Self.appendCodecConfig(release, location: 3, to: &e)
            e.append(Int32(1)); Self.appendContent(release, to: &e)
            e.append(Int32(1)); e.append(Int32(1))  // one channel
            e.append(true); e.append(Int32(1))
            e.append(Int32(1)); Self.appendCodecConfig(release, location: 1, to: &e)
            if release >= .android14 {
                e.append(true); e.append("Gate 12"); e.append(Int32(2)); e.append(Int32(0))
            }
            if release >= .android15 { e.append(Int32(-60)) }

            let metadata = Self.metadata(release)
            var parcel = Parcel()
            try metadata.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try BluetoothLeBroadcastMetadata(from: &reader) == metadata)
            #expect(reader.isAtEnd)
        }
    }

    @Test(arguments: releases)
    func emptyAndMissingValues(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var metadata = BluetoothLeBroadcastMetadata(sourceDevice: nil, broadcastId: 1)
            metadata.broadcastCode = []
            var e = Parcel()
            e.append(Int32(0)); e.append(Int32(0))  // address type, no device
            e.append(Int32(0)); e.append(Int32(1)); e.append(Int32(0)); e.append(false)
            e.append(Int32(0)); e.append(Int32(0))  // an empty code: both lengths
            e.append(Int32(0)); e.append(Int32(0))  // delay, no subgroups
            if release >= .android14 { e.append(false); e.appendNullString(); e.append(Int32(0)); e.append(Int32(0)) }
            if release >= .android15 { e.append(Int32(127)) }
            var parcel = Parcel()
            try metadata.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try BluetoothLeBroadcastMetadata(from: &reader) == metadata)

            metadata.broadcastCode = nil
            parcel = Parcel()
            try metadata.write(to: &parcel)
            reader = parcel.reader()
            #expect(try BluetoothLeBroadcastMetadata(from: &reader).broadcastCode == nil)
        }
    }

    @Test func mismatchedLengthsThrow() throws {
        try AndroidRelease.$scoped.withValue(.android15) {
            var parcel = Parcel()
            parcel.append(Int64(0)); parcel.append(Int32(4)); parcel.append(bytes: [1, 2])
            var reader = parcel.reader()
            #expect(throws: ParcelError.self) { try BluetoothLeAudioCodecConfigMetadata(from: &reader) }
        }
    }
}
