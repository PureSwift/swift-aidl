import Binder

/// `android.view.Surface`: where to draw, as the producer end of a buffer
/// queue.
///
/// Matches `Surface.writeToParcel` and the native `view::Surface` it ends
/// with, for ``AndroidRelease/current``: the name, whether it has one buffer,
/// a marker for the kind of producer, and the producer's binder; Android 12
/// adds the binder of the layer it draws into.
///
/// This is the handle only: it can be received and passed on, and
/// ``producer`` is the native `IGraphicBufferProducer` to queue buffers to.
public struct Surface: BinderParcelable, Sendable {

    /// The producer is a binder, the only kind Android still sends: `bque`.
    private static let bufferQueue: Int32 = 0x6271_7565

    /// Names the surface in logs.
    public var name: String?
    public var isSingleBuffered: Bool

    /// The native `IGraphicBufferProducer`, or `nil` for a released surface.
    public var producer: (any IBinder)?

    /// The layer the surface draws into, where the sender gave one. Android 12
    /// added it.
    public var surfaceControlHandle: (any IBinder)?

    public init(
        name: String? = nil, producer: (any IBinder)?, isSingleBuffered: Bool = false,
        surfaceControlHandle: (any IBinder)? = nil
    ) {
        self.name = name
        self.producer = producer
        self.isSingleBuffered = isSingleBuffered
        self.surfaceControlHandle = surfaceControlHandle
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try reader.readString()
        isSingleBuffered = try reader.readInt32() != 0
        let kind = try reader.readInt32()
        guard kind == Self.bufferQueue else { throw ParcelError.invalidLength(kind) }
        producer = try reader.readStrongBinder()
        if AndroidRelease.current >= .android12 { surfaceControlHandle = try reader.readStrongBinder() }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(name)
        parcel.append(isSingleBuffered)
        parcel.append(Self.bufferQueue)
        parcel.appendStrongBinder(producer)
        if AndroidRelease.current >= .android12 { parcel.appendStrongBinder(surfaceControlHandle) }
    }
}

extension Surface: Hashable {

    /// Equal when they hold the same binder objects and their names match.
    public static func == (lhs: Surface, rhs: Surface) -> Bool {
        lhs.name == rhs.name && lhs.isSingleBuffered == rhs.isSingleBuffered
            && lhs.producer === rhs.producer && lhs.surfaceControlHandle === rhs.surfaceControlHandle
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(producer.map { ObjectIdentifier($0) })
    }
}
