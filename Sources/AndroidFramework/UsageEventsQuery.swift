import Binder

/// `android.app.usage.UsageEventsQuery`: which usage events to return.
/// Android 15 added it.
///
/// Matches `UsageEventsQuery.writeToParcel`, unchanged in Android 16: the
/// time range, the event types, the user and the package names. Each array is
/// preceded by its length, which `writeIntArray` and `writeStringArray` then
/// write again; Java rejects a query whose two lengths differ.
public struct UsageEventsQuery: BinderParcelable, Hashable, Sendable {

    /// Wall-clock milliseconds, as is the next.
    public var beginTimeMillis: Int64
    public var endTimeMillis: Int64

    /// `UsageEvents.Event.*` types; none means all.
    public var eventTypes: [Int32]

    /// `UserHandle.USER_NULL` (`-10000`) for the calling user.
    public var userId: Int32

    /// None means all. A null name, which Java's builder never sends, reads
    /// as empty.
    public var packageNames: [String]

    public init(
        beginTimeMillis: Int64, endTimeMillis: Int64, eventTypes: [Int32] = [],
        userId: Int32 = -10000, packageNames: [String] = []
    ) {
        self.beginTimeMillis = beginTimeMillis
        self.endTimeMillis = endTimeMillis
        self.eventTypes = eventTypes
        self.userId = userId
        self.packageNames = packageNames
    }

    public init(from reader: inout Parcel.Reader) throws {
        let begin = try reader.readInt64()
        let end = try reader.readInt64()
        let typeCount = try reader.readInt32()
        let types = try reader.readInt32Array() ?? []
        guard types.count == typeCount else { throw ParcelError.invalidLength(typeCount) }
        let userId = try reader.readInt32()
        let nameCount = try reader.readInt32()
        let names = try reader.readStringArray() ?? []
        guard names.count == nameCount else { throw ParcelError.invalidLength(nameCount) }
        self.init(
            beginTimeMillis: begin, endTimeMillis: end, eventTypes: types, userId: userId,
            packageNames: names.map { $0 ?? "" }
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(beginTimeMillis)
        parcel.append(endTimeMillis)
        parcel.append(Int32(eventTypes.count))
        parcel.appendInt32Array(eventTypes)
        parcel.append(userId)
        parcel.append(Int32(packageNames.count))
        parcel.appendStringArray(packageNames)
    }
}
