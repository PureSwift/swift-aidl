import Binder

/// `android.content.AttributionSource`: which app, and which chain of apps
/// on its behalf, is accessing permission-protected data.
///
/// Java writes only its `AttributionSourceState`, a structured parcelable
/// declared in `frameworks/native/libs/permission/aidl`, so this matches that
/// AIDL's Java backend:
///
/// | Field | Wire form |
/// |---|---|
/// | (size) | `int32` byte count, including itself |
/// | `pid`, `uid`, `deviceId` | `int32` each |
/// | `packageName`, `attributionTag` | nullable `String16` each |
/// | `token` | strong binder, or null |
/// | `renouncedPermissions` | nullable `String16` array |
/// | `next` | array of typed `AttributionSourceState` objects |
///
/// Fields a shorter (older) parcel leaves out take their AIDL defaults, and
/// bytes past the fields this type knows are skipped. Fields are read in
/// place rather than from a copy, so that the token stays attached to the
/// parcel it arrived in.
///
/// The receiving framework service checks the uid against the binder caller,
/// so a client sends its own uid and pid, and usually a token.
public struct AttributionSource: BinderParcelable, Sendable {

    /// The process accessing the data, or `-1`.
    public var pid: Int32

    /// The app accessing the data, or `-1`.
    public var uid: Int32

    /// The virtual device the data is read from; `0` is the default device.
    public var deviceID: Int32

    /// The package accessing the data.
    public var packageName: String?

    /// The attribution tag within that package.
    public var attributionTag: String?

    /// Identifies this source to the permission service across calls.
    public var token: (any IBinder)?

    /// Permissions to treat as revoked even when granted.
    public var renouncedPermissions: [String]?

    /// The app that receives the data next, if this source forwards it. Java
    /// uses an array as a workaround; it holds at most one element.
    public var next: [AttributionSource]

    public init(
        pid: Int32 = -1,
        uid: Int32 = -1,
        deviceID: Int32 = 0,
        packageName: String? = nil,
        attributionTag: String? = nil,
        token: (any IBinder)? = nil,
        renouncedPermissions: [String]? = nil,
        next: [AttributionSource] = []
    ) {
        self.pid = pid
        self.uid = uid
        self.deviceID = deviceID
        self.packageName = packageName
        self.attributionTag = attributionTag
        self.token = token
        self.renouncedPermissions = renouncedPermissions
        self.next = next
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        self.init()
        let start = reader.offset
        let size = try reader.readInt32()
        guard size >= 4, size.isMultiple(of: 4) else { throw ParcelError.invalidLength(size) }
        let end = start + Int(size)
        func more(_ reader: Parcel.Reader) -> Bool { reader.offset < end }

        if more(reader) { pid = try reader.readInt32() }
        if more(reader) { uid = try reader.readInt32() }
        if more(reader) { deviceID = try reader.readInt32() }
        if more(reader) { packageName = try reader.readString() }
        if more(reader) { attributionTag = try reader.readString() }
        if more(reader) { token = try reader.readStrongBinder() }
        if more(reader) { renouncedPermissions = try Self.readStrings(from: &reader) }
        if more(reader) { next = try Self.readNext(from: &reader) }

        guard reader.offset <= end else { throw ParcelError.invalidLength(size) }
        _ = try reader.read(count: end - reader.offset)
    }

    public func write(to parcel: inout Parcel) throws {
        // The size comes first but depends on the fields, and a binder token
        // must be written where it lands so its object offset is recorded. So
        // measure the fields in a scratch parcel, then write them for real.
        parcel.append(Int32(size))
        writeOwnFields(to: &parcel)
        parcel.append(Int32(next.count))
        for source in next {
            parcel.append(Int32(1))
            try source.write(to: &parcel)
        }
    }

    /// The size written before the fields, which it includes. The sources in
    /// ``next`` are measured the same way rather than written, since each would
    /// write its own twice, doubling the work at every level.
    private var size: Int {
        var fields = Parcel()
        writeOwnFields(to: &fields)
        return 4 + fields.count + 4 + next.reduce(0) { $0 + 4 + $1.size }
    }

    /// The fields before ``next``.
    private func writeOwnFields(to parcel: inout Parcel) {
        parcel.append(pid)
        parcel.append(uid)
        parcel.append(deviceID)
        Self.write(packageName, to: &parcel)
        Self.write(attributionTag, to: &parcel)
        parcel.appendStrongBinder(token)
        if let renouncedPermissions {
            parcel.append(Int32(renouncedPermissions.count))
            for permission in renouncedPermissions { parcel.append(permission) }
        } else {
            parcel.append(Int32(-1))
        }
    }
}

public extension AttributionSource {

    /// Equal when every field is, comparing tokens by object identity.
    static func == (lhs: AttributionSource, rhs: AttributionSource) -> Bool {
        lhs.pid == rhs.pid && lhs.uid == rhs.uid && lhs.deviceID == rhs.deviceID
            && lhs.packageName == rhs.packageName && lhs.attributionTag == rhs.attributionTag
            && lhs.token.map(ObjectIdentifier.init) == rhs.token.map(ObjectIdentifier.init)
            && lhs.renouncedPermissions == rhs.renouncedPermissions && lhs.next == rhs.next
    }
}

extension AttributionSource: Equatable { }

private extension AttributionSource {

    static func write(_ string: String?, to parcel: inout Parcel) {
        if let string { parcel.append(string) } else { parcel.appendNullString() }
    }

    static func readStrings(from reader: inout Parcel.Reader) throws -> [String]? {
        let count = try reader.readInt32()
        guard count >= 0 else { return nil }
        return try (0 ..< count).map { _ in
            guard let string = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            return string
        }
    }

    /// `createTypedArray`: a count (`-1` for a null array, read as empty), then
    /// each element behind a presence marker.
    static func readNext(from reader: inout Parcel.Reader) throws -> [AttributionSource] {
        let count = try reader.readInt32()
        guard count >= 0 else { return [] }
        return try (0 ..< count).map { _ in
            guard try reader.readInt32() != 0 else { throw ParcelError.invalidLength(-1) }
            return try AttributionSource(from: &reader)
        }
    }
}
