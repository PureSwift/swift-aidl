import Binder

/// `android.net.wifi.usd.Characteristics`: the limits of Wi-Fi unsynchronized
/// service discovery on the device.
///
/// Matches `Characteristics.writeToParcel` in Android 16, which added it.
public struct WifiUsdCharacteristics: BinderParcelable, Equatable, Sendable {

    /// By the names that Java's class has as `KEY_*`.
    public var characteristics: Bundle?

    public init(characteristics: Bundle?) {
        self.characteristics = characteristics
    }

    public init(from reader: inout Parcel.Reader) throws {
        characteristics = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendBundle(characteristics)
    }
}

/// `android.net.wifi.usd.PublishConfig`: a service to announce with Wi-Fi
/// unsynchronized service discovery.
///
/// Matches `PublishConfig.writeToParcel` in Android 16, which added it.
public struct WifiUsdPublishConfig: BinderParcelable, Hashable, Sendable {

    public var serviceName: [UInt8]?

    /// How long to go on, or `0` for until the first match.
    public var ttlSeconds: Int32 = 0

    /// `SERVICE_PROTO_TYPE_*`.
    public var serviceProtocolType: Int32 = 0

    public var txMatchFilterTlv: [UInt8]?
    public var rxMatchFilterTlv: [UInt8]?
    public var serviceSpecificInfo: [UInt8]?

    /// In MHz.
    public var operatingFrequencies: [Int32]?

    /// `TRANSMISSION_TYPE_*`.
    public var solicitedTransmissionType: Int32 = 0

    public var announcementPeriodMillis: Int32 = 0
    public var areEventsEnabled = false

    public init(serviceName: [UInt8]?) {
        self.serviceName = serviceName
    }

    public init(from reader: inout Parcel.Reader) throws {
        serviceName = try reader.readBytes()
        ttlSeconds = try reader.readInt32()
        serviceProtocolType = try reader.readInt32()
        txMatchFilterTlv = try reader.readBytes()
        rxMatchFilterTlv = try reader.readBytes()
        serviceSpecificInfo = try reader.readBytes()
        operatingFrequencies = try reader.readInt32Array()
        solicitedTransmissionType = try reader.readInt32()
        announcementPeriodMillis = try reader.readInt32()
        areEventsEnabled = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendByteArray(serviceName)
        parcel.append(ttlSeconds)
        parcel.append(serviceProtocolType)
        parcel.appendByteArray(txMatchFilterTlv)
        parcel.appendByteArray(rxMatchFilterTlv)
        parcel.appendByteArray(serviceSpecificInfo)
        parcel.appendInt32Array(operatingFrequencies)
        parcel.append(solicitedTransmissionType)
        parcel.append(announcementPeriodMillis)
        parcel.append(areEventsEnabled)
    }
}

/// `android.net.wifi.usd.SubscribeConfig`: a service to find with Wi-Fi
/// unsynchronized service discovery.
///
/// Matches `SubscribeConfig.writeToParcel` in Android 16, which added it.
public struct WifiUsdSubscribeConfig: BinderParcelable, Hashable, Sendable {

    public var serviceName: [UInt8]?

    /// How long to go on, or `0` for until the first match.
    public var ttlSeconds: Int32 = 0

    /// `SERVICE_PROTO_TYPE_*`.
    public var serviceProtocolType: Int32 = 0

    public var txMatchFilterTlv: [UInt8]?
    public var rxMatchFilterTlv: [UInt8]?
    public var serviceSpecificInfo: [UInt8]?

    /// In MHz.
    public var operatingFrequencies: [Int32]?

    /// `SUBSCRIBE_TYPE_*`.
    public var subscribeType: Int32 = 0

    public var queryPeriodMillis: Int32 = 0

    /// In MHz.
    public var recommendedFrequencies: [Int32]?

    public init(serviceName: [UInt8]?) {
        self.serviceName = serviceName
    }

    public init(from reader: inout Parcel.Reader) throws {
        serviceName = try reader.readBytes()
        ttlSeconds = try reader.readInt32()
        serviceProtocolType = try reader.readInt32()
        txMatchFilterTlv = try reader.readBytes()
        rxMatchFilterTlv = try reader.readBytes()
        serviceSpecificInfo = try reader.readBytes()
        operatingFrequencies = try reader.readInt32Array()
        subscribeType = try reader.readInt32()
        queryPeriodMillis = try reader.readInt32()
        recommendedFrequencies = try reader.readInt32Array()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendByteArray(serviceName)
        parcel.append(ttlSeconds)
        parcel.append(serviceProtocolType)
        parcel.appendByteArray(txMatchFilterTlv)
        parcel.appendByteArray(rxMatchFilterTlv)
        parcel.appendByteArray(serviceSpecificInfo)
        parcel.appendInt32Array(operatingFrequencies)
        parcel.append(subscribeType)
        parcel.append(queryPeriodMillis)
        parcel.appendInt32Array(recommendedFrequencies)
    }
}
