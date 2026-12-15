import Binder

/// `android.view.SurfaceControl`: a layer of the compositor, SurfaceFlinger.
///
/// Matches `SurfaceControl.writeToParcel`, unchanged in Java from Android 11
/// through 16: the name as a `String8`, the size, then whether there is a
/// layer and the native ``Layer``.
///
/// This is the handle only: it can be received and passed on, which keeps the
/// layer alive while the binders are held.
public struct SurfaceControl: BinderParcelable, Hashable, Sendable {

    /// The native `SurfaceControl`.
    ///
    /// Matches the native `SurfaceControl::writeToParcel` for
    /// ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 11 | the client and handle, a buffer producer, and the transform hint |
    /// | 12 | no producer; the layer ID before the hint, and the size and format after it |
    /// | 14 | ``name`` added after the layer ID |
    public struct Layer: BinderParcelable, Sendable {

        /// The sender's `ISurfaceComposerClient` connection.
        public var client: any IBinder

        /// Identifies the layer to SurfaceFlinger.
        public var handle: any IBinder

        /// Android 11 only: the layer's `IGraphicBufferProducer`.
        public var producer: (any IBinder)?

        /// Android 12 and later.
        public var layerId: Int32 = 0

        /// Android 14 and later.
        public var name = ""

        /// How the display is rotated, as `NATIVE_WINDOW_TRANSFORM_*`.
        public var transformHint: UInt32 = 0

        /// Android 12 and later.
        public var width: UInt32 = 0

        /// Android 12 and later.
        public var height: UInt32 = 0

        /// `PixelFormat.*`. Android 12 and later.
        public var format: UInt32 = 0

        public init(client: any IBinder, handle: any IBinder) {
            self.client = client
            self.handle = handle
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            guard let client = try reader.readStrongBinder(), let handle = try reader.readStrongBinder() else {
                throw ParcelError.invalidLength(-1)
            }
            self.init(client: client, handle: handle)
            guard release >= .android12 else {
                producer = try reader.readStrongBinder()
                transformHint = UInt32(bitPattern: try reader.readInt32())
                return
            }
            layerId = try reader.readInt32()
            if release >= .android14 {
                guard let name = try reader.readString() else { throw ParcelError.invalidLength(-1) }
                self.name = name
            }
            transformHint = UInt32(bitPattern: try reader.readInt32())
            width = UInt32(bitPattern: try reader.readInt32())
            height = UInt32(bitPattern: try reader.readInt32())
            format = UInt32(bitPattern: try reader.readInt32())
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.appendStrongBinder(client)
            parcel.appendStrongBinder(handle)
            guard release >= .android12 else {
                parcel.appendStrongBinder(producer)
                parcel.append(Int32(bitPattern: transformHint))
                return
            }
            parcel.append(layerId)
            if release >= .android14 { parcel.append(name) }
            parcel.append(Int32(bitPattern: transformHint))
            parcel.append(Int32(bitPattern: width))
            parcel.append(Int32(bitPattern: height))
            parcel.append(Int32(bitPattern: format))
        }
    }

    /// Names the layer in logs.
    public var name: String?
    public var width: Int32
    public var height: Int32

    /// `nil` once the sender released it.
    public var layer: Layer?

    public init(name: String? = nil, width: Int32 = 0, height: Int32 = 0, layer: Layer?) {
        self.name = name
        self.width = width
        self.height = height
        self.layer = layer
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try reader.readString8()
        width = try reader.readInt32()
        height = try reader.readInt32()
        layer = try reader.readPresent(Layer.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(name)
        parcel.append(width)
        parcel.append(height)
        try parcel.appendPresent(layer)
    }
}

extension SurfaceControl.Layer: Hashable {

    /// Equal when they hold the same binder objects and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.client === rhs.client && lhs.handle === rhs.handle && lhs.producer === rhs.producer
            && lhs.layerId == rhs.layerId && lhs.name == rhs.name && lhs.transformHint == rhs.transformHint
            && lhs.width == rhs.width && lhs.height == rhs.height && lhs.format == rhs.format
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(client))
        hasher.combine(ObjectIdentifier(handle))
        hasher.combine(layerId)
    }
}
