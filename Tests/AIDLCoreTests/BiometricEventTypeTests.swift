@testable import AndroidFramework
import Binder
import Testing

/// The `android.hardware.biometrics.events` types, against field lists taken
/// from Android 15 and 16's Java `writeToParcel`.
@Suite struct BiometricEventTypeTests {

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
    }

    @Test func sensorAndReason() throws {
        try Self.check(AuthenticationStartedInfo(biometricSourceType: .face, requestReason: 4), from: .android15) { p, _ in
            Self.ints(1, to: &p)
            Self.strings("FACE", to: &p)
            Self.ints(4, to: &p)
        }
        try Self.check(AuthenticationStoppedInfo(biometricSourceType: .iris, requestReason: 3), from: .android15) { p, _ in
            Self.ints(1, to: &p)
            Self.strings("IRIS", to: &p)
            Self.ints(3, to: &p)
        }
    }

    @Test func acquiredAndFailed() throws {
        let acquired = AuthenticationAcquiredInfo(biometricSourceType: .fingerprint, requestReason: 4, acquiredInfo: 7)
        try Self.check(acquired, from: .android15) { p, _ in
            Self.ints(1, to: &p)
            Self.strings("FINGERPRINT", to: &p)
            Self.ints(4, 7, to: &p)
        }
        let failed = AuthenticationFailedInfo(biometricSourceType: .fingerprint, requestReason: 4, userId: 10)
        try Self.check(failed, from: .android15) { p, _ in
            Self.ints(1, to: &p)
            Self.strings("FINGERPRINT", to: &p)
            Self.ints(4, 10, to: &p)
        }
    }

    /// The first byte says whether there is a message, which is left out
    /// otherwise.
    @Test(arguments: ["Try again", nil]) func messages(_ message: String?) throws {
        let error = AuthenticationErrorInfo(
            biometricSourceType: .face, requestReason: 4, errString: message, errCode: 5)
        try Self.check(error, from: .android15) { p, _ in
            Self.ints(message == nil ? 0 : 4, 1, to: &p)
            Self.strings("FACE", to: &p)
            Self.ints(4, to: &p)
            if let message { Self.strings(message, to: &p) }
            Self.ints(5, to: &p)
        }
        let help = AuthenticationHelpInfo(
            biometricSourceType: .face, requestReason: 4, helpString: message, helpCode: 6)
        try Self.check(help, from: .android15) { p, _ in
            Self.ints(message == nil ? 0 : 4, 1, to: &p)
            Self.strings("FACE", to: &p)
            Self.ints(4, to: &p)
            if let message { Self.strings(message, to: &p) }
            Self.ints(6, to: &p)
        }
    }

    @Test(arguments: [true, false]) func succeeded(isStrong: Bool) throws {
        let info = AuthenticationSucceededInfo(
            biometricSourceType: .fingerprint, requestReason: 4, isStrongBiometric: isStrong, userId: 10)
        try Self.check(info, from: .android15) { p, _ in
            Self.ints(isStrong ? 4 : 0, 1, to: &p)
            Self.strings("FINGERPRINT", to: &p)
            Self.ints(4, 10, to: &p)
        }
    }
}
