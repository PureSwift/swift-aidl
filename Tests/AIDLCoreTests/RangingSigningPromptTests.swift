import Binder
import Testing
@testable import AndroidFramework

/// Wi-Fi ranging, signing and biometric prompt parcelables against their Java
/// `writeToParcel` layouts.
@Suite struct RangingSigningPromptTests {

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

    private static let mac = MacAddress(rawValue: 0x0200_0000_0001)

    private static var location: ResponderLocation {
        var location = ResponderLocation()
        location.isValid = true
        location.isZValid = true
        location.isMapImageValid = true
        location.latitudeUncertainty = 1; location.latitude = 2
        location.longitudeUncertainty = 3; location.longitude = 4
        location.altitudeType = 5; location.altitudeUncertainty = 6; location.altitude = 7
        location.datum = 8
        location.isRegisteredLocationDse = true
        location.lciVersion = 9; location.expectedToMove = 10
        location.floorNumber = 11; location.heightAboveFloorMeters = 12; location.heightAboveFloorUncertaintyMeters = 13
        location.retentionExpires = true
        location.colocatedBssids = [mac]
        location.civicLocationCountryCode = "US"; location.civicLocationString = "here"
        location.civicLocation = CivicLocation(countryCode: "US", elements: [3: [67], 1: [65, 66]])
        location.mapImageType = 14; location.mapImageUri = "https://example.com"
        return location
    }

    private static func appendLocation(to parcel: inout Parcel) throws {
        ints([1, 0, 1, 1, 0, 0, 1], to: &parcel)
        for value in [1.0, 2, 3, 4] { parcel.appendDouble(value) }
        parcel.append(Int32(5)); parcel.appendDouble(6); parcel.appendDouble(7)
        ints([8, 0, 1, 0, 9, 10], to: &parcel)
        for value in [11.0, 12, 13] { parcel.appendDouble(value) }
        ints([0, 1, 0], to: &parcel)
        try parcel.appendParcelableList([mac])
        parcel.append("US"); parcel.append("here")
        parcel.append("android.net.wifi.rtt.CivicLocation")
        parcel.append(Int32(1)); parcel.append("US")
        ints([2, 1, 13], to: &parcel); parcel.append(bytes: [65, 66])  // VAL_BYTEARRAY, ascending keys
        ints([3, 13], to: &parcel); parcel.append(bytes: [67])
        parcel.append(Int32(14)); parcel.append("https://example.com")
    }

    @Test func responderLocation() throws {
        try Self.check(Self.location) { try Self.appendLocation(to: &$0) }
    }

    @Test func rangingResultAcrossReleases() throws {
        var result = RangingResult()
        result.status = 0
        result.macAddress = Self.mac
        result.distanceMm = 1; result.distanceStdDevMm = 2; result.rssi = -40
        result.attemptedMeasurements = 3; result.successfulMeasurements = 4
        result.lci = [5]
        result.responderLocation = Self.location
        result.rangingTimestampMillis = 6
        func expect(_ tail: @escaping (inout Parcel) throws -> Void) -> (inout Parcel) throws -> Void {
            {
                Self.ints([0, 1], to: &$0); try Self.mac.write(to: &$0)
                Self.ints([0, 1, 2, -40, 3, 4], to: &$0)
                $0.append(bytes: [5]); $0.append(Int32(-1))
                $0.append("android.net.wifi.rtt.ResponderLocation"); try Self.appendLocation(to: &$0)
                $0.append(Int64(6)); try tail(&$0)
            }
        }
        try Self.check(result, on: [.android11], expected: expect { _ in })
        result.is80211mcMeasurement = true
        try Self.check(result, on: [.android12, .android13], expected: expect { $0.append(Int32(1)) })
        result.measurementChannelFrequencyMHz = 5180; result.measurementBandwidth = 2
        func tail14(_ parcel: inout Parcel) { Self.ints([1, 5180, 2], to: &parcel) }
        try Self.check(result, on: [.android14], expected: expect { tail14(&$0) })
        let vendorData = OuiKeyedData(oui: 7, data: PersistableBundle(["key": .int(1)]))
        result.is80211azNtbMeasurement = true
        result.minTimeBetweenNtbMeasurementsMicros = 8; result.maxTimeBetweenNtbMeasurementsMicros = 9
        result.initiatorTxLtfRepetitions = 10; result.responderTxLtfRepetitions = 11
        result.txSpatialStreams = 12; result.rxSpatialStreams = 13
        result.vendorData = [vendorData]
        func tail15(_ parcel: inout Parcel) throws {
            tail14(&parcel); parcel.append(Int32(1)); parcel.append(Int64(8)); parcel.append(Int64(9))
            Self.ints([10, 11, 12, 13], to: &parcel); try parcel.appendParcelableList([vendorData])
        }
        try Self.check(result, on: [.android15], expected: expect { try tail15(&$0) })
        result.isRangingFrameProtected = true
        result.pasnComebackAfterMillis = 14; result.pasnComebackCookie = [15]; result.secureHeLtfProtocolVersion = 16
        try Self.check(result, on: [.android16], expected: expect {
            try tail15(&$0); Self.ints([0, 1, 0], to: &$0); $0.append(Int64(14)); $0.append(bytes: [15])
            $0.append(Int32(16))
        })
    }

    @Test func rangingResultOfPeer() throws {
        var result = RangingResult()
        result.peerHandle = 9
        try Self.check(result, on: [.android11]) {
            Self.ints([1, 0, 1, 9, 0, 0, -127, 0, 0, -1, -1], to: &$0); $0.appendNullString(); $0.append(Int64(0))
        }
    }

    @Test func signingDetails() throws {
        let key = Bundle.Value.lengthPrefixed(type: 21, bytes: [1, 2, 3, 4])
        let details = SigningInfo.Details(
            signatures: [Signature([1])], signatureSchemeVersion: 3, publicKeys: [key],
            pastSigningCertificates: [Signature([2])]
        )
        try Self.check(SigningDetails(details), on: [.android13, .android16]) {
            Self.ints([0, 1, 1], to: &$0); $0.append(bytes: [1])
            Self.ints([3, 1, 21, 4], to: &$0); $0.appendRaw([1, 2, 3, 4])
            Self.ints([1, 1], to: &$0); $0.append(bytes: [2])
        }
        try Self.check(SigningDetails(), on: [.android13, .android16]) { $0.append(Int32(1)) }
    }

    @Test func promptInfoAcrossReleases() throws {
        var info = PromptInfo()
        info.title = "title"; info.subtitle = "subtitle"; info.description = "description"
        info.usesDefaultTitle = true
        info.deviceCredentialTitle = "a"; info.deviceCredentialSubtitle = "b"; info.deviceCredentialDescription = "c"
        info.negativeButtonText = "no"
        info.isDeviceCredentialAllowed = true
        info.authenticators = 15
        info.receivesSystemEvents = true
        info.allowedSensorIds = [3, 4]
        func appendMiddle(to parcel: inout Parcel) throws {
            for text in ["a", "b", "c", "no"] { try parcel.appendCharSequence(CharSequence(text)) }
            // The sensor ids are a list of `VAL_INTEGER`.
            Self.ints([1, 1, 15, 0, 1, 2, 1, 3, 1, 4, 0], to: &parcel)
        }
        func appendTitle(to parcel: inout Parcel) throws {
            try parcel.appendCharSequence("title"); parcel.append(Int32(1)); try parcel.appendCharSequence("subtitle")
        }
        try Self.check(info, on: [.android12]) {
            try appendTitle(to: &$0); try $0.appendCharSequence("description"); try appendMiddle(to: &$0)
        }
        info.ignoresEnrollmentState = true
        try Self.check(info, on: [.android12L]) {
            try appendTitle(to: &$0); try $0.appendCharSequence("description"); try appendMiddle(to: &$0); Self.ints([1], to: &$0)
        }
        try Self.check(info, on: [.android13]) {
            try appendTitle(to: &$0); try $0.appendCharSequence("description"); try appendMiddle(to: &$0); Self.ints([1, 0], to: &$0)
        }
        info.usesDefaultSubtitle = true
        try Self.check(info, on: [.android14]) {
            try appendTitle(to: &$0); $0.append(Int32(1)); try $0.appendCharSequence("description"); try appendMiddle(to: &$0)
            Self.ints([1, 0], to: &$0)
        }
        let bitmap = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([1, 2, 3, 4]))
        info.logoRes = 5; info.logoBitmap = bitmap; info.logoDescription = "logo"
        info.contentView = .moreOptionsButton(description: "more")
        info.showsEmergencyCallButton = true
        info.callerForConfirmDeviceCredentialActivity = ComponentName(packageName: "com.example", className: "A")
        func append15(to parcel: inout Parcel) throws {
            parcel.append(Int32(5)); parcel.append(Int32(1)); try bitmap.write(to: &parcel); parcel.append("logo")
            try appendTitle(to: &parcel); parcel.append(Int32(1)); try parcel.appendCharSequence("description")
            parcel.append("android.hardware.biometrics.PromptContentViewWithMoreOptionsButton"); parcel.append("more")
            try appendMiddle(to: &parcel); Self.ints([1, 0, 1, 0], to: &parcel)
            parcel.append("android.content.ComponentName"); parcel.append("com.example"); parcel.append("A")
        }
        try Self.check(info, on: [.android15]) { try append15(to: &$0) }
        info.confirmDeviceCredentialClassName = "B"
        try Self.check(info, on: [.android16]) { try append15(to: &$0); $0.append("B") }
    }

    @Test func promptListView() throws {
        let view = PromptContentView.verticalList([.plainText("x"), .bulletedText("y")], description: "list")
        var parcel = Parcel(), expected = Parcel()
        try PromptContentView.write(view, to: &parcel)
        expected.append("android.hardware.biometrics.PromptVerticalListContentView")
        expected.append(Int32(2))
        for (name, text) in [("PromptContentItemPlainText", "x"), ("PromptContentItemBulletedText", "y")] {
            var item = Parcel()
            item.append("android.hardware.biometrics." + name); item.append(text)
            Self.ints([4, Int32(item.bytes.count)], to: &expected); expected.appendRaw(item.bytes)
        }
        expected.append("list")
        #expect(parcel == expected)
        var reader = parcel.reader()
        #expect(try PromptContentView.readParcelable(from: &reader) == view && reader.isAtEnd)

        var other = Parcel()
        other.append("android.graphics.Rect")
        var otherReader = other.reader()
        #expect(throws: ParcelableClassError.self) { try PromptContentView.readParcelable(from: &otherReader) }
    }
}
