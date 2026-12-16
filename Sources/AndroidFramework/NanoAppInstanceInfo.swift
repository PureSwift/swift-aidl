import Binder

/// `android.hardware.location.NanoAppInstanceInfo`: a nanoapp that is loaded
/// on a context hub.
///
/// Matches `NanoAppInstanceInfo.writeToParcel`, unchanged from Android 11
/// through 16.
public struct NanoAppInstanceInfo: BinderParcelable, Hashable, Sendable {

    public var publisher: String?
    public var name: String?
    public var handle: Int32
    public var appId: Int64
    public var appVersion: Int32
    public var contextHubId: Int32 = 0
    public var neededReadMemoryBytes: Int32 = 0
    public var neededWriteMemoryBytes: Int32 = 0
    public var neededExecutableMemoryBytes: Int32 = 0
    public var neededSensors: [Int32] = []
    public var outputEvents: [Int32] = []

    public init(handle: Int32, appId: Int64, appVersion: Int32) {
        self.handle = handle
        self.appId = appId
        self.appVersion = appVersion
    }

    public init(from reader: inout Parcel.Reader) throws {
        publisher = try reader.readString()
        name = try reader.readString()
        handle = try reader.readInt32()
        appId = try reader.readInt64()
        appVersion = try reader.readInt32()
        contextHubId = try reader.readInt32()
        neededReadMemoryBytes = try reader.readInt32()
        neededWriteMemoryBytes = try reader.readInt32()
        neededExecutableMemoryBytes = try reader.readInt32()
        neededSensors = try reader.readCountedInt32Array()
        outputEvents = try reader.readCountedInt32Array()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(publisher)
        parcel.appendOptionalString(name)
        parcel.append(handle)
        parcel.append(appId)
        parcel.append(appVersion)
        parcel.append(contextHubId)
        parcel.append(neededReadMemoryBytes)
        parcel.append(neededWriteMemoryBytes)
        parcel.append(neededExecutableMemoryBytes)
        parcel.appendCountedInt32Array(neededSensors)
        parcel.appendCountedInt32Array(outputEvents)
    }
}
