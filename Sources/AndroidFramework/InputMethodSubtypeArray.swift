import Binder

/// `android.view.inputmethod.InputMethodSubtypeArray`: an input method's
/// subtypes, compressed.
///
/// Matches `InputMethodSubtypeArray.writeToParcel`, unchanged from Android 11
/// through 16: the count and, unless it is zero, the decompressed size and
/// the compressed bytes.
///
/// The bytes are gzip data, which this package neither compresses nor
/// decompresses. To read the subtypes, decompress ``compressedData`` and pass
/// the result to ``decode(_:)``. To send some, compress what ``encode(_:)``
/// returns. An array read from a parcel can be sent on as it is.
public struct InputMethodSubtypeArray: BinderParcelable, Hashable, Sendable {

    /// The number of subtypes.
    public var count: Int32

    /// The size of the data once decompressed. Java ignores the data if it
    /// does not have this size.
    public var decompressedSize: Int32

    /// The subtypes as gzip data, `nil` when there are none.
    public var compressedData: [UInt8]?

    /// An array of no subtypes.
    public init() {
        self.init(count: 0, decompressedSize: 0, compressedData: nil)
    }

    public init(count: Int32, decompressedSize: Int32, compressedData: [UInt8]?) {
        self.count = count
        self.decompressedSize = decompressedSize
        self.compressedData = compressedData
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        if count > 0 {
            decompressedSize = try reader.readInt32()
            compressedData = try reader.readBytes()
        }
    }

    /// Like Java, writes an empty array when there is no data.
    public func write(to parcel: inout Parcel) throws {
        guard count > 0, decompressedSize > 0, let compressedData else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(count)
        parcel.append(decompressedSize)
        parcel.append(bytes: compressedData)
    }

    /// The subtypes in decompressed data, in the layout of
    /// ``AndroidRelease/current``.
    public static func decode(_ decompressedData: [UInt8]) throws -> [InputMethodSubtype] {
        var reader = Parcel(bytes: decompressedData).reader()
        return try reader.readTypedArray(InputMethodSubtype.self) ?? []
    }

    /// The data to compress for `subtypes`, in the layout of
    /// ``AndroidRelease/current``.
    public static func encode(_ subtypes: [InputMethodSubtype]) throws -> [UInt8] {
        var parcel = Parcel()
        try parcel.appendTypedArray(subtypes)
        return parcel.bytes
    }
}
