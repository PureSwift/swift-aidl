import Binder
import SystemPackage
import Testing
@testable import AndroidFramework

/// `WifiP2pInfo`, `SharedMemory`, `VerifyCredentialResponse`, `KeyEvent`
/// and `SubscriptionPlan` against their Java `writeToParcel` layouts.
@Suite struct FourMethodBlockerTests {

    private static func words(_ build: (inout Parcel) -> Void) -> [UInt8] {
        var parcel = Parcel()
        build(&parcel)
        return parcel.bytes
    }

    private static func roundTrip<T: BinderParcelable & Equatable>(_ value: T, expected: [UInt8]) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected)
        var reader = parcel.reader()
        #expect(try T(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    // MARK: WifiP2pInfo

    @Test func wifiP2pInfoMatchesItsJavaLayout() throws {
        try Self.roundTrip(
            WifiP2pInfo(groupFormed: true, isGroupOwner: false, groupOwnerAddress: [192, 168, 49, 1]),
            expected: Self.words {
                $0.append(Int32(1)); $0.append(Int32(0)); $0.append(Int32(1)); $0.append(bytes: [192, 168, 49, 1])
            }
        )
        try Self.roundTrip(WifiP2pInfo(), expected: Self.words { for _ in 0 ..< 3 { $0.append(Int32(0)) } })
    }

    @Test func wifiP2pInfoDropsAnAddressJavaCannotRead() throws {
        var parcel = Parcel(bytes: Self.words {
            $0.append(Int32(1)); $0.append(Int32(1)); $0.append(Int32(1)); $0.append(bytes: [1, 2, 3])
        })
        var reader = parcel.reader()
        #expect(try WifiP2pInfo(from: &reader) == WifiP2pInfo(groupFormed: true, isGroupOwner: true))
        parcel = Parcel()
        #expect(throws: WifiP2pInfoError.invalidAddressLength(3)) {
            try WifiP2pInfo(groupOwnerAddress: [1, 2, 3]).write(to: &parcel)
        }
    }

    // MARK: SharedMemory

    @Test func sharedMemoryIsItsDescriptor() throws {
        let (read, write) = try FileDescriptor.pipe()
        defer { try? read.close(); try? write.close() }
        var parcel = Parcel()
        try SharedMemory(read).write(to: &parcel)
        var expected = Parcel()
        expected.append(fileDescriptor: read)
        #expect(parcel.bytes == expected.bytes)
        #expect(parcel.objectOffsets == [0])
        var reader = parcel.reader()
        // In process the parcel holds this same descriptor.
        #expect(try SharedMemory(from: &reader).fileDescriptor == read)
        #expect(reader.isAtEnd)
    }

    // MARK: VerifyCredentialResponse

    @Test func verifyCredentialResponseOnAndroid12AndLater() throws {
        let response = VerifyCredentialResponse(
            responseCode: .ok, timeout: 0, gatekeeperHAT: [1, 2, 3], gatekeeperPasswordHandle: 0x1234_5678_9ABC
        )
        try AndroidRelease.$scoped.withValue(.android12) { () throws in
            try Self.roundTrip(response, expected: Self.words {
                $0.append(Int32(0)); $0.append(Int32(0)); $0.append(bytes: [1, 2, 3]); $0.append(Int64(0x1234_5678_9ABC))
            })
            try Self.roundTrip(
                VerifyCredentialResponse(responseCode: .retry, timeout: 30_000),
                expected: Self.words {
                    $0.append(Int32(1)); $0.append(Int32(30_000)); $0.appendNullBytes(); $0.append(Int64(0))
                }
            )
        }
    }

    @Test func verifyCredentialResponseOnAndroid11() throws {
        try AndroidRelease.$scoped.withValue(.android11) { () throws in
            try Self.roundTrip(
                VerifyCredentialResponse(responseCode: .ok, gatekeeperHAT: [9, 8]),
                expected: Self.words { $0.append(Int32(0)); $0.append(Int32(2)); $0.append(bytes: [9, 8]) }
            )
            try Self.roundTrip(
                VerifyCredentialResponse(responseCode: .retry, timeout: 5_000),
                expected: Self.words { $0.append(Int32(1)); $0.append(Int32(5_000)) }
            )
            try Self.roundTrip(VerifyCredentialResponse(responseCode: .ok), expected: Self.words {
                $0.append(Int32(0)); $0.append(Int32(0))
            })
            try Self.roundTrip(VerifyCredentialResponse(responseCode: .error), expected: Self.words {
                $0.append(Int32(-1))
            })
            // The payload's own length must match the one before it.
            let parcel = Parcel(bytes: Self.words { $0.append(Int32(0)); $0.append(Int32(3)); $0.append(bytes: [1, 2]) })
            var reader = parcel.reader()
            #expect(throws: ParcelError.self) { try VerifyCredentialResponse(from: &reader) }
        }
    }

    // MARK: KeyEvent

    @Test func keyEventMatchesItsJavaLayout() throws {
        let event = KeyEvent(
            id: 11, deviceId: 3, source: 0x101, displayId: 0, hmac: [0xAA, 0xBB], action: 0, keyCode: 29,
            repeatCount: 1, metaState: 0x1, scanCode: 30, flags: 0x8, downTime: 1_000, eventTime: 1_050, characters: nil
        )
        try Self.roundTrip(event, expected: Self.words {
            $0.append(Int32(2))
            for value: Int32 in [11, 3, 0x101, 0] { $0.append(value) }
            $0.append(bytes: [0xAA, 0xBB])
            for value: Int32 in [0, 29, 1, 0x1, 30, 0x8] { $0.append(value) }
            $0.append(Int64(1_000)); $0.append(Int64(1_050))
            $0.appendNullString()
        })
        var withCharacters = event
        withCharacters.hmac = nil
        withCharacters.characters = "abc"
        var parcel = Parcel()
        try withCharacters.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try KeyEvent(from: &reader) == withCharacters)
    }

    // MARK: SubscriptionPlan

    @Test func subscriptionPlanMatchesItsJavaLayout() throws {
        let rule = RecurrenceRule(start: "2024-01-01T00:00Z[UTC]", period: "P1M")
        let plan = SubscriptionPlan(
            cycleRule: rule, title: "Plan", summary: nil, dataLimitBytes: 5_000_000_000, dataLimitBehavior: 1,
            dataUsageBytes: 1_000, dataUsageTime: 1_700_000_000_000, networkTypes: [13, 20], subscriptionStatus: 2
        )
        for release in [AndroidRelease.android15, .android16] {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expected = Parcel()
                expected.append("android.util.RecurrenceRule")
                expected.append("2024-01-01T00:00Z[UTC]"); expected.appendNullString(); expected.append("P1M")
                try expected.appendCharSequence("Plan"); try expected.appendCharSequence(nil)
                expected.append(Int64(5_000_000_000)); expected.append(Int32(1))
                expected.append(Int64(1_000)); expected.append(Int64(1_700_000_000_000))
                expected.appendInt32Array([13, 20])
                if release >= .android16 { expected.append(Int32(2)) }
                var parcel = Parcel()
                try plan.write(to: &parcel)
                #expect(parcel.bytes == expected.bytes)
                var reader = parcel.reader()
                var read = plan
                if release < .android16 { read.subscriptionStatus = 0 }
                #expect(try SubscriptionPlan(from: &reader) == read)
                #expect(reader.isAtEnd)
            }
        }
    }
}
