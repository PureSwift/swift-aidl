import Binder

/// `android.hardware.location.NanoApp`: a nanoapp to load on a context hub.
///
/// Matches `NanoApp.writeToParcel`, unchanged from Android 11 through 16.
public struct NanoApp: BinderParcelable, Hashable, Sendable {

    public var publisher: String?
    public var name: String?
    public var appId: Int64
    public var appVersion: Int32
    public var neededReadMemoryBytes: Int32 = 0
    public var neededWriteMemoryBytes: Int32 = 0
    public var neededExecutableMemoryBytes: Int32 = 0
    public var neededSensors: [Int32] = []
    public var outputEvents: [Int32] = []
    public var appBinary: [UInt8]

    public init(publisher: String? = nil, name: String?, appId: Int64, appVersion: Int32, appBinary: [UInt8]) {
        self.publisher = publisher
        self.name = name
        self.appId = appId
        self.appVersion = appVersion
        self.appBinary = appBinary
    }

    public init(from reader: inout Parcel.Reader) throws {
        publisher = try reader.readString()
        name = try reader.readString()
        appId = try reader.readInt64()
        appVersion = try reader.readInt32()
        neededReadMemoryBytes = try reader.readInt32()
        neededWriteMemoryBytes = try reader.readInt32()
        neededExecutableMemoryBytes = try reader.readInt32()
        neededSensors = try reader.readCountedInt32Array()
        outputEvents = try reader.readCountedInt32Array()
        appBinary = try reader.readCountedBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(publisher)
        parcel.appendOptionalString(name)
        parcel.append(appId)
        parcel.append(appVersion)
        parcel.append(neededReadMemoryBytes)
        parcel.append(neededWriteMemoryBytes)
        parcel.append(neededExecutableMemoryBytes)
        parcel.appendCountedInt32Array(neededSensors)
        parcel.appendCountedInt32Array(outputEvents)
        parcel.appendCountedBytes(appBinary)
    }
}
