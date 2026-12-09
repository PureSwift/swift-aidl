import Binder

/// `android.view.autofill.AutofillId`: identifies a view, or a virtual child
/// of one, for autofill and content capture.
///
/// Matches `AutofillId.writeToParcel`: the view id and a flags word as
/// `int32`s; the session id as an `int32` if the flags say there is one; then
/// a virtual child id as an `int32` or `int64`, if the flags say there is one.
public struct AutofillId: BinderParcelable, Hashable, Sendable {

    /// The view's id.
    public var viewID: Int32

    /// The autofill session, if the id belongs to one.
    public var sessionID: Int32?

    /// The virtual child within the view, if this names one.
    public var virtualID: VirtualID?

    /// Flag bits this type does not interpret, kept so they are sent back.
    private var otherFlags: Int32 = 0

    public init(viewID: Int32, sessionID: Int32? = nil, virtualID: VirtualID? = nil) {
        self.viewID = viewID
        self.sessionID = sessionID
        self.virtualID = virtualID
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.viewID = try reader.readInt32()
        let flags = try reader.readInt32()
        self.sessionID = flags & Self.hasSession != 0 ? try reader.readInt32() : nil
        if flags & Self.isVirtualInt != 0 {
            self.virtualID = .int(try reader.readInt32())
        } else if flags & Self.isVirtualLong != 0 {
            self.virtualID = .long(try reader.readInt64())
        } else {
            self.virtualID = nil
        }
        self.otherFlags = flags & ~(Self.hasSession | Self.isVirtualInt | Self.isVirtualLong)
    }

    public func write(to parcel: inout Parcel) throws {
        var flags = otherFlags
        if sessionID != nil { flags |= Self.hasSession }
        switch virtualID {
        case .int: flags |= Self.isVirtualInt
        case .long: flags |= Self.isVirtualLong
        case nil: break
        }
        parcel.append(viewID)
        parcel.append(flags)
        if let sessionID { parcel.append(sessionID) }
        switch virtualID {
        case let .int(id): parcel.append(id)
        case let .long(id): parcel.append(id)
        case nil: break
        }
    }

    private static let isVirtualInt: Int32 = 0x1
    private static let isVirtualLong: Int32 = 0x2
    private static let hasSession: Int32 = 0x4
}

public extension AutofillId {

    /// A virtual child id, which Java stores as either width.
    enum VirtualID: Hashable, Sendable {
        case int(Int32)
        case long(Int64)
    }
}
