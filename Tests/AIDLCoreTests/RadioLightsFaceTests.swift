import Binder
import Testing
@testable import AndroidFramework

/// `Face`, `LightState` and `RadioManager.BandConfig` against their Java
/// `writeToParcel` layouts.
@Suite struct RadioLightsFaceTests {

    @Test func faceMatchesItsJavaLayout() throws {
        let face = Face(name: "Face 1", biometricId: 7, deviceId: 0x1_0000_0002)
        var expected = Parcel()
        expected.append("Face 1")
        expected.append(Int32(7))
        expected.append(Int64(0x1_0000_0002))
        var parcel = Parcel()
        try face.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Face(from: &reader) == face)
        #expect(reader.isAtEnd)
    }

    @Test func lightStateAddsThePlayerIdInAndroid12() throws {
        let state = LightState(color: 0x00FF_0000, playerId: 2)
        for (release, expected) in [(AndroidRelease.android11, [Int32(0x00FF_0000)]), (.android12, [0x00FF_0000, 2])] {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var parcel = Parcel()
                try state.write(to: &parcel)
                var words = Parcel()
                expected.forEach { words.append($0) }
                #expect(parcel.bytes == words.bytes)
                var reader = parcel.reader()
                let read = try LightState(from: &reader)
                #expect(read == LightState(color: 0x00FF_0000, playerId: release >= .android12 ? 2 : 0))
                #expect(reader.isAtEnd)
            }
        }
    }

    private static func words(_ values: [Int32]) -> [UInt8] {
        var parcel = Parcel()
        values.forEach { parcel.append($0) }
        return parcel.bytes
    }

    @Test func fmBandConfigMatchesItsJavaLayout() throws {
        let descriptor = RadioManager.BandDescriptor(region: 0, type: .fmHD, lowerLimit: 87_500, upperLimit: 108_000, spacing: 100)
        let config = RadioManager.BandConfig.fm(RadioManager.FmBandConfig(
            descriptor: descriptor, stereo: true, rds: false, trafficAnnouncement: true,
            alternateFrequency: false, emergencyAnnouncement: true
        ))
        var parcel = Parcel()
        try config.write(to: &parcel)
        #expect(parcel.bytes == Self.words([0, 2, 87_500, 108_000, 100, 1, 0, 1, 0, 1]))
        var reader = parcel.reader()
        #expect(try RadioManager.BandConfig(from: &reader) == config)
        #expect(reader.isAtEnd)
    }

    @Test func amBandConfigMatchesItsJavaLayout() throws {
        let descriptor = RadioManager.BandDescriptor(region: 1, type: .am, lowerLimit: 531, upperLimit: 1_602, spacing: 9)
        let config = RadioManager.BandConfig.am(RadioManager.AmBandConfig(descriptor: descriptor, stereo: false))
        var parcel = Parcel()
        try config.write(to: &parcel)
        #expect(parcel.bytes == Self.words([1, 0, 531, 1_602, 9, 0]))
        var reader = parcel.reader()
        #expect(try RadioManager.BandConfig(from: &reader) == config)
        #expect(reader.isAtEnd)
    }

    @Test func rejectsAnUnsupportedBand() throws {
        var parcel = Parcel(bytes: Self.words([0, 9, 0, 0, 0]))
        var reader = parcel.reader()
        #expect(throws: RadioManagerError.unsupportedBand(9)) { try RadioManager.BandConfig(from: &reader) }

        let mismatched = RadioManager.BandConfig.am(RadioManager.AmBandConfig(
            descriptor: RadioManager.BandDescriptor(region: 0, type: .fm, lowerLimit: 0, upperLimit: 0, spacing: 0),
            stereo: true
        ))
        parcel = Parcel()
        #expect(throws: RadioManagerError.unsupportedBand(1)) { try mismatched.write(to: &parcel) }
    }
}
