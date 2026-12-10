import Binder

/// `android.graphics.drawable.Icon`: an image from a bitmap, a resource, a
/// URI or encoded bytes, with an optional tint.
///
/// Matches `Icon.writeToParcel` for ``AndroidRelease/current``; from Android
/// 15 a resource icon also carries ``Content/resource(packageName:id:useMonochrome:insetScale:)``'s
/// monochrome flag and inset scale.
///
/// A bitmap icon's pixels may arrive in shared memory; see ``Bitmap``. Encoded
/// data is written in place, which Java reads at any size; data that arrives
/// in shared memory throws ``IconError/sharedMemoryUnsupported``.
public struct Icon: BinderParcelable, Equatable, Sendable {

    public enum Content: Equatable, Sendable {

        /// `TYPE_BITMAP`.
        case bitmap(Bitmap)

        /// `TYPE_ADAPTIVE_BITMAP`: a bitmap masked to the launcher's shape.
        case adaptiveBitmap(Bitmap)

        /// `TYPE_RESOURCE`. The monochrome flag and inset scale are written
        /// from Android 15.
        case resource(packageName: String?, id: Int32, useMonochrome: Bool = false, insetScale: Float = 0)

        /// `TYPE_DATA`: an encoded image, such as PNG.
        case data([UInt8])

        /// `TYPE_URI`.
        case uri(String?)

        /// `TYPE_URI_ADAPTIVE_BITMAP`.
        case adaptiveBitmapURI(String?)
    }

    public var content: Content
    public var tintList: ColorStateList?

    /// `BlendMode.toValue`; `5` (`SRC_IN`) by default.
    public var blendMode: Int32 = 5

    public init(_ content: Content) {
        self.content = content
    }

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        switch type {
        case Self.bitmap:
            content = .bitmap(try Bitmap(from: &reader))
        case Self.adaptiveBitmap:
            content = .adaptiveBitmap(try Bitmap(from: &reader))
        case Self.resource:
            let packageName = try reader.readString()
            let id = try reader.readInt32()
            if AndroidRelease.current >= .android15 {
                content = .resource(
                    packageName: packageName, id: id, useMonochrome: try reader.readBool(),
                    insetScale: try reader.readFloat()
                )
            } else {
                content = .resource(packageName: packageName, id: id)
            }
        case Self.data:
            let length = try reader.readInt32()
            let blobLength = try reader.readInt32()
            guard blobLength == length, length >= 0 else { throw ParcelError.invalidLength(blobLength) }
            guard try reader.readInt32() == Self.inPlaceBlob else { throw IconError.sharedMemoryUnsupported }
            content = .data(Array(try reader.read(count: Int(length))))
        case Self.uri:
            content = .uri(try reader.readString())
        case Self.adaptiveBitmapURI:
            content = .adaptiveBitmapURI(try reader.readString())
        default:
            throw ParcelError.invalidLength(type)
        }
        tintList = try reader.readPresent(ColorStateList.self)
        blendMode = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        switch content {
        case let .bitmap(bitmap):
            parcel.append(Self.bitmap)
            try bitmap.write(to: &parcel)
        case let .adaptiveBitmap(bitmap):
            parcel.append(Self.adaptiveBitmap)
            try bitmap.write(to: &parcel)
        case let .resource(packageName, id, useMonochrome, insetScale):
            parcel.append(Self.resource)
            parcel.appendOptionalString(packageName)
            parcel.append(id)
            if AndroidRelease.current >= .android15 {
                parcel.append(useMonochrome)
                parcel.appendFloat(insetScale)
            }
        case let .data(bytes):
            parcel.append(Self.data)
            parcel.append(Int32(bytes.count))
            // `writeBlob`: the length, the blob kind, then the bytes.
            parcel.append(Int32(bytes.count))
            parcel.append(Self.inPlaceBlob)
            parcel.appendRaw(bytes)
        case let .uri(uri):
            parcel.append(Self.uri)
            parcel.appendOptionalString(uri)
        case let .adaptiveBitmapURI(uri):
            parcel.append(Self.adaptiveBitmapURI)
            parcel.appendOptionalString(uri)
        }
        try parcel.appendPresent(tintList)
        parcel.append(blendMode)
    }

    static let bitmap: Int32 = 1
    static let resource: Int32 = 2
    static let data: Int32 = 3
    static let uri: Int32 = 4
    static let adaptiveBitmap: Int32 = 5
    static let adaptiveBitmapURI: Int32 = 6

    /// `BLOB_INPLACE`.
    static let inPlaceBlob: Int32 = 0
}

/// An ``Icon`` that cannot be read.
public enum IconError: Error, Equatable, Sendable {

    /// Encoded data passed in shared memory rather than in place.
    case sharedMemoryUnsupported
}

/// `android.content.res.ColorStateList`: colors chosen by view state.
///
/// Matches `ColorStateList.writeToParcel`: the number of state specs, each
/// spec as an int array, then the colors as an int array.
public struct ColorStateList: BinderParcelable, Hashable, Sendable {

    /// For each color, the `android.R.attr.state_*` values that select it;
    /// negative for a state that must be off.
    public var stateSpecs: [[Int32]]

    /// ARGB colors, one per state spec.
    public var colors: [Int32]

    public init(stateSpecs: [[Int32]], colors: [Int32]) {
        self.stateSpecs = stateSpecs
        self.colors = colors
    }

    /// A single color for every state.
    public init(color: Int32) {
        self.init(stateSpecs: [[]], colors: [color])
    }

    public init(from reader: inout Parcel.Reader) throws {
        let count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        var specs = [[Int32]]()
        for _ in 0 ..< count { specs.append(try reader.readInt32Array() ?? []) }
        self.init(stateSpecs: specs, colors: try reader.readInt32Array() ?? [])
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(stateSpecs.count))
        for spec in stateSpecs { parcel.appendInt32Array(spec) }
        parcel.appendInt32Array(colors)
    }
}
