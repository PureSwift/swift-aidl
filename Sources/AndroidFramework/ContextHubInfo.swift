import Binder

/// `android.hardware.location.ContextHubInfo`: a context hub, the
/// low-power processor that runs nanoapps.
///
/// Matches `ContextHubInfo.writeToParcel` for ``AndroidRelease/current``:
/// the id as an `int32`, the name, vendor and toolchain as strings, the
/// platform and toolchain versions as `int32`s, the peak MIPS and the
/// stopped, sleep and peak power draws as `float`s, the maximum packet
/// length as an `int32`, the CHRE platform id as an `int64`, the CHRE API
/// major and minor versions (each `writeByte`, an `int32`), the CHRE patch
/// version as an `int32`, the supported sensors as their count followed by
/// `writeIntArray` (which counts them again), the memory regions as a
/// typed array, then, from Android 15, whether it supports reliable
/// messages.
public struct ContextHubInfo: BinderParcelable, Hashable, Sendable {

    public var id: Int32
    public var name: String?
    public var vendor: String?
    public var toolchain: String?
    public var platformVersion: Int32
    public var toolchainVersion: Int32
    public var peakMips: Float
    public var stoppedPowerDrawMw: Float
    public var sleepPowerDrawMw: Float
    public var peakPowerDrawMw: Float
    public var maxPacketLengthBytes: Int32
    public var chrePlatformId: Int64
    public var chreApiMajorVersion: Int8
    public var chreApiMinorVersion: Int8

    /// Java keeps this as a `short`.
    public var chrePatchVersion: Int16
    public var supportedSensors: [Int32]
    public var memoryRegions: [MemoryRegion]

    /// Not written before Android 15.
    public var supportsReliableMessages: Bool

    public init(
        id: Int32, name: String?, vendor: String?, toolchain: String?, platformVersion: Int32 = 0,
        toolchainVersion: Int32 = 0, peakMips: Float = 0, stoppedPowerDrawMw: Float = 0, sleepPowerDrawMw: Float = 0,
        peakPowerDrawMw: Float = 0, maxPacketLengthBytes: Int32 = 0, chrePlatformId: Int64 = 0,
        chreApiMajorVersion: Int8 = 0, chreApiMinorVersion: Int8 = 0, chrePatchVersion: Int16 = 0,
        supportedSensors: [Int32] = [], memoryRegions: [MemoryRegion] = [], supportsReliableMessages: Bool = false
    ) {
        self.id = id
        self.name = name
        self.vendor = vendor
        self.toolchain = toolchain
        self.platformVersion = platformVersion
        self.toolchainVersion = toolchainVersion
        self.peakMips = peakMips
        self.stoppedPowerDrawMw = stoppedPowerDrawMw
        self.sleepPowerDrawMw = sleepPowerDrawMw
        self.peakPowerDrawMw = peakPowerDrawMw
        self.maxPacketLengthBytes = maxPacketLengthBytes
        self.chrePlatformId = chrePlatformId
        self.chreApiMajorVersion = chreApiMajorVersion
        self.chreApiMinorVersion = chreApiMinorVersion
        self.chrePatchVersion = chrePatchVersion
        self.supportedSensors = supportedSensors
        self.memoryRegions = memoryRegions
        self.supportsReliableMessages = supportsReliableMessages
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            id: try reader.readInt32(), name: try reader.readString(), vendor: try reader.readString(),
            toolchain: try reader.readString()
        )
        platformVersion = try reader.readInt32()
        toolchainVersion = try reader.readInt32()
        peakMips = try reader.readFloat()
        stoppedPowerDrawMw = try reader.readFloat()
        sleepPowerDrawMw = try reader.readFloat()
        peakPowerDrawMw = try reader.readFloat()
        maxPacketLengthBytes = try reader.readInt32()
        chrePlatformId = try reader.readInt64()
        chreApiMajorVersion = Int8(truncatingIfNeeded: try reader.readInt32())
        chreApiMinorVersion = Int8(truncatingIfNeeded: try reader.readInt32())
        chrePatchVersion = Int16(truncatingIfNeeded: try reader.readInt32())
        // `readIntArray` into an array of the first count, which must match.
        let count = try reader.readInt32()
        let sensors = try reader.readInt32Array() ?? []
        guard sensors.count == count else { throw ParcelError.invalidLength(Int32(sensors.count)) }
        supportedSensors = sensors
        memoryRegions = try reader.readTypedArray(MemoryRegion.self) ?? []
        if AndroidRelease.current >= .android15 { supportsReliableMessages = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.appendOptionalString(name)
        parcel.appendOptionalString(vendor)
        parcel.appendOptionalString(toolchain)
        parcel.append(platformVersion)
        parcel.append(toolchainVersion)
        for value in [peakMips, stoppedPowerDrawMw, sleepPowerDrawMw, peakPowerDrawMw] { parcel.appendFloat(value) }
        parcel.append(maxPacketLengthBytes)
        parcel.append(chrePlatformId)
        parcel.append(Int32(chreApiMajorVersion))
        parcel.append(Int32(chreApiMinorVersion))
        parcel.append(Int32(chrePatchVersion))
        parcel.append(Int32(supportedSensors.count))
        parcel.appendInt32Array(supportedSensors)
        try parcel.appendTypedArray(memoryRegions)
        if AndroidRelease.current >= .android15 { parcel.append(supportsReliableMessages) }
    }
}

/// `android.hardware.location.MemoryRegion`: a region of a context hub's
/// memory.
///
/// Matches `MemoryRegion.writeToParcel`, unchanged from Android 11 through
/// 16: the size and free size in bytes, then whether it is readable,
/// writable and executable, each an `int32`.
public struct MemoryRegion: BinderParcelable, Hashable, Sendable {

    public var sizeBytes: Int32
    public var sizeBytesFree: Int32
    public var isReadable: Bool
    public var isWritable: Bool
    public var isExecutable: Bool

    public init(
        sizeBytes: Int32, sizeBytesFree: Int32, isReadable: Bool = true, isWritable: Bool = false,
        isExecutable: Bool = false
    ) {
        self.sizeBytes = sizeBytes
        self.sizeBytesFree = sizeBytesFree
        self.isReadable = isReadable
        self.isWritable = isWritable
        self.isExecutable = isExecutable
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            sizeBytes: try reader.readInt32(), sizeBytesFree: try reader.readInt32(),
            isReadable: try reader.readInt32() != 0, isWritable: try reader.readInt32() != 0,
            isExecutable: try reader.readInt32() != 0
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sizeBytes)
        parcel.append(sizeBytesFree)
        for flag in [isReadable, isWritable, isExecutable] { parcel.append(Int32(flag ? 1 : 0)) }
    }
}
