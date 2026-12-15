import Binder

/// `android.os.Bundle`: a map from string keys to typed values.
///
/// Matches `BaseBundle.writeToParcelInner` and `Parcel.writeValue`:
///
/// - an empty bundle is a single `int32` zero;
/// - otherwise an `int32` byte length of the map data, the magic `'BNDL'`, an
///   `int32` entry count, then each key as a `String16` followed by its value:
///   an `int32` type tag and the value's own encoding.
///
/// Values are read in place, so a binder in the bundle stays attached to the
/// parcel it arrived in. Bundles written by native code (`'BNDN'`) are read
/// too. Parcelables, lists, maps and the like, which need Java classes to
/// decode, are kept as ``Value/lengthPrefixed(type:bytes:)`` and written back
/// unchanged; any binder or file descriptor inside one is not carried.
///
/// Such values have a length prefix from Android 13. Before that they can only
/// be read by decoding them, so on Android 11 and 12 a parcelable must be of
/// one of the classes in ``Value/knownParcelables``. Reading fails on other
/// classes.
public struct Bundle: BinderParcelable, Sendable, Equatable {

    /// The entries. Written in key order; Java does not depend on the order.
    public var values: [String: Value]

    public init(_ values: [String: Value] = [:]) {
        self.values = values
    }

    public subscript(key: String) -> Value? {
        get { values[key] }
        set { values[key] = newValue }
    }

    public var isEmpty: Bool {
        values.isEmpty
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        let length = try reader.readInt32()
        guard length != 0 else {
            self.init()
            return
        }
        guard length > 0, length.isMultiple(of: 4) else { throw ParcelError.invalidLength(length) }
        let magic = try reader.readInt32()
        guard magic == Self.magic || magic == Self.nativeMagic else { throw ParcelError.invalidLength(magic) }
        let end = reader.offset + Int(length)
        let count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        var values = [String: Value](minimumCapacity: Int(count))
        for _ in 0 ..< count {
            guard let key = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            values[key] = try Value(from: &reader)
        }
        guard reader.offset <= end else { throw ParcelError.invalidLength(length) }
        _ = try reader.read(count: end - reader.offset)
        self.init(values)
    }

    public func write(to parcel: inout Parcel) throws {
        guard !values.isEmpty else {
            parcel.append(Int32(0))
            return
        }
        // The length comes first but a binder value must be written where it
        // lands, so measure the map, then write it.
        parcel.append(Int32(try mapSize()))
        parcel.append(Self.magic)
        parcel.append(Int32(values.count))
        for key in values.keys.sorted() {
            parcel.append(key)
            try values[key]!.write(to: &parcel)
        }
    }

    /// The size of the whole bundle: a zero, or a length, magic and map.
    func encodedSize() throws -> Int {
        isEmpty ? 4 : 8 + (try mapSize())
    }

    /// The size of the entry count and the entries. Nested bundles, and text,
    /// which can have bundles in its spans, are measured the same way rather
    /// than written, since each bundle would write its contents twice, doubling
    /// the work at every level.
    private func mapSize() throws -> Int {
        var size = 4
        for (key, value) in values {
            var entry = Parcel()
            entry.append(key)
            // The sizes here start with the value's type.
            switch value {
            case let .bundle(bundle), let .persistableBundle(bundle):
                size += 4 + (try bundle.encodedSize())
            case let .charSequence(text):
                size += 4 + (try CharSequence.encodedSize(of: text))
            case let .charSequenceArray(texts):
                size += 8 + (try texts.reduce(0) { $0 + (try CharSequence.encodedSize(of: $1)) })
            default:
                try value.write(to: &entry)
            }
            size += entry.count
        }
        return size
    }

    /// `'BNDL'`, written by Java.
    static let magic: Int32 = 0x4C44_4E42

    /// `'BNDN'`, written by native `PersistableBundle`.
    static let nativeMagic: Int32 = 0x4C44_4E44
}

// MARK: - Values

public extension Bundle {

    /// A value in a bundle, by its `Parcel.VAL_*` type.
    enum Value: Sendable {
        case null
        case string(String)
        case int(Int32)
        case long(Int64)
        case short(Int16)
        case byte(Int8)
        case char(UTF16.CodeUnit)
        case float(Float)
        case double(Double)
        case bool(Bool)
        indirect case bundle(Bundle)
        indirect case persistableBundle(Bundle)
        case binder((any IBinder)?)
        case charSequence(CharSequence?)
        case charSequenceArray([CharSequence?])
        case byteArray([UInt8])
        case stringArray([String?])
        case intArray([Int32])
        case longArray([Int64])
        case shortArray([Int16])
        case booleanArray([Bool])
        case charArray([UTF16.CodeUnit])
        case floatArray([Float])
        case doubleArray([Double])
        case size(width: Int32, height: Int32)
        case sizeF(width: Float, height: Float)
        case sparseBooleanArray([SparseBoolean])
        /// A value Java writes with a length prefix from Android 13, kept as
        /// its bytes without the prefix: a parcelable, list, map, sparse array,
        /// parcelable or object array, or serializable. Binder objects inside
        /// it are not carried.
        case lengthPrefixed(type: Int32, bytes: [UInt8])
    }

    /// One entry of a `SparseBooleanArray`.
    struct SparseBoolean: Equatable, Hashable, Sendable {
        public var key: Int32
        public var value: Bool

        public init(key: Int32, value: Bool) {
            self.key = key
            self.value = value
        }
    }
}

/// `Parcel.VAL_*`.
private enum ValueType {
    static let null: Int32 = -1
    static let string: Int32 = 0
    static let integer: Int32 = 1
    static let map: Int32 = 2
    static let bundle: Int32 = 3
    static let parcelable: Int32 = 4
    static let short: Int32 = 5
    static let long: Int32 = 6
    static let float: Int32 = 7
    static let double: Int32 = 8
    static let boolean: Int32 = 9
    static let charSequence: Int32 = 10
    static let list: Int32 = 11
    static let sparseArray: Int32 = 12
    static let byteArray: Int32 = 13
    static let stringArray: Int32 = 14
    static let binder: Int32 = 15
    static let parcelableArray: Int32 = 16
    static let objectArray: Int32 = 17
    static let intArray: Int32 = 18
    static let longArray: Int32 = 19
    static let byte: Int32 = 20
    static let serializable: Int32 = 21
    static let sparseBooleanArray: Int32 = 22
    static let booleanArray: Int32 = 23
    static let charSequenceArray: Int32 = 24
    static let persistableBundle: Int32 = 25
    static let size: Int32 = 26
    static let sizeF: Int32 = 27
    static let doubleArray: Int32 = 28
    static let char: Int32 = 29
    static let shortArray: Int32 = 30
    static let charArray: Int32 = 31
    static let floatArray: Int32 = 32

    /// `Parcel.isLengthPrefixed`.
    static let lengthPrefixed: Set<Int32> = [map, parcelable, list, sparseArray, parcelableArray, objectArray, serializable]
}

extension Bundle.Value: Equatable {

    /// Equal when the encodings are: the same type and contents, binders
    /// compared by identity (as `Parcel` compares the objects it carries), and
    /// floating-point values by bit pattern, as Java's boxed `equals` does.
    public static func == (lhs: Bundle.Value, rhs: Bundle.Value) -> Bool {
        var left = Parcel(), right = Parcel()
        guard (try? lhs.write(to: &left)) != nil, (try? rhs.write(to: &right)) != nil else {
            return false
        }
        return left == right
    }
}

extension Bundle.Value {

    init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        if ValueType.lengthPrefixed.contains(type) {
            guard AndroidRelease.current >= .android13 else {
                var end = reader
                try Nesting.deeper(&end) { try Self.skip(type, in: &$0) }
                self = .lengthPrefixed(type: type, bytes: Array(try reader.read(count: end.offset - reader.offset)))
                return
            }
            let length = try reader.readInt32()
            guard length >= 0 else { throw ParcelError.invalidLength(length) }
            self = .lengthPrefixed(type: type, bytes: Array(try reader.read(count: Int(length))))
            return
        }
        switch type {
        case ValueType.bundle:
            self = try Self.readBundle(from: &reader).map(Self.bundle) ?? .null
        case ValueType.persistableBundle:
            self = try Self.readBundle(from: &reader).map(Self.persistableBundle) ?? .null
        default:
            self = try Self(flat: type, from: &reader)
        }
    }

    /// A value that holds no others, read apart from ones that do so that
    /// nesting them takes little stack.
    @inline(never)
    private init(flat type: Int32, from reader: inout Parcel.Reader) throws {
        switch type {
        case ValueType.null:
            self = .null
        case ValueType.string:
            self = try reader.readString().map(Self.string) ?? .null
        case ValueType.integer:
            self = .int(try reader.readInt32())
        case ValueType.short:
            self = .short(Int16(truncatingIfNeeded: try reader.readInt32()))
        case ValueType.byte:
            self = .byte(Int8(truncatingIfNeeded: try reader.readInt32()))
        case ValueType.char:
            self = .char(UTF16.CodeUnit(truncatingIfNeeded: try reader.readInt32()))
        case ValueType.long:
            self = .long(try reader.readInt64())
        case ValueType.float:
            self = .float(try reader.read(bitPattern: Float.self))
        case ValueType.double:
            self = .double(try reader.read(bitPattern: Double.self))
        case ValueType.boolean:
            self = .bool(try reader.readInt32() != 0)
        case ValueType.binder:
            self = .binder(try reader.readStrongBinder())
        case ValueType.charSequence:
            self = .charSequence(try reader.readCharSequence())
        case ValueType.charSequenceArray:
            self = try Self.readArray(from: &reader) { try $0.readCharSequence() }.map(Self.charSequenceArray) ?? .null
        case ValueType.byteArray:
            self = try reader.readBytes().map(Self.byteArray) ?? .null
        case ValueType.stringArray:
            self = try Self.readArray(from: &reader) { try $0.readString() }.map(Self.stringArray) ?? .null
        case ValueType.intArray:
            self = try Self.readArray(from: &reader) { try $0.readInt32() }.map(Self.intArray) ?? .null
        case ValueType.longArray:
            self = try Self.readArray(from: &reader) { try $0.readInt64() }.map(Self.longArray) ?? .null
        case ValueType.shortArray:
            self = try Self.readArray(from: &reader) { Int16(truncatingIfNeeded: try $0.readInt32()) }.map(Self.shortArray) ?? .null
        case ValueType.booleanArray:
            self = try Self.readArray(from: &reader) { try $0.readInt32() != 0 }.map(Self.booleanArray) ?? .null
        case ValueType.charArray:
            self = try Self.readArray(from: &reader) { UTF16.CodeUnit(truncatingIfNeeded: try $0.readInt32()) }.map(Self.charArray) ?? .null
        case ValueType.floatArray:
            self = try Self.readArray(from: &reader) { try $0.read(bitPattern: Float.self) }.map(Self.floatArray) ?? .null
        case ValueType.doubleArray:
            self = try Self.readArray(from: &reader) { try $0.read(bitPattern: Double.self) }.map(Self.doubleArray) ?? .null
        case ValueType.size:
            self = .size(width: try reader.readInt32(), height: try reader.readInt32())
        case ValueType.sizeF:
            self = .sizeF(width: try reader.read(bitPattern: Float.self), height: try reader.read(bitPattern: Float.self))
        case ValueType.sparseBooleanArray:
            self = try Self.readArray(from: &reader) {
                Bundle.SparseBoolean(key: try $0.readInt32(), value: try $0.readInt32() != 0)
            }.map(Self.sparseBooleanArray) ?? .null
        default:
            throw ParcelError.invalidLength(type)
        }
    }

    func write(to parcel: inout Parcel) throws {
        switch self {
        case let .bundle(value):
            parcel.append(ValueType.bundle)
            try value.write(to: &parcel)
        case let .persistableBundle(value):
            parcel.append(ValueType.persistableBundle)
            try value.write(to: &parcel)
        default:
            try writeFlat(to: &parcel)
        }
    }

    @inline(never)
    private func writeFlat(to parcel: inout Parcel) throws {
        switch self {
        case .bundle, .persistableBundle:
            break
        case .null:
            parcel.append(ValueType.null)
        case let .string(value):
            parcel.append(ValueType.string)
            parcel.append(value)
        case let .int(value):
            parcel.append(ValueType.integer)
            parcel.append(value)
        case let .long(value):
            parcel.append(ValueType.long)
            parcel.append(value)
        case let .short(value):
            parcel.append(ValueType.short)
            parcel.append(Int32(value))
        case let .byte(value):
            parcel.append(ValueType.byte)
            parcel.append(Int32(value))
        case let .char(value):
            parcel.append(ValueType.char)
            parcel.append(Int32(value))
        case let .float(value):
            parcel.append(ValueType.float)
            parcel.append(bitPattern: value)
        case let .double(value):
            parcel.append(ValueType.double)
            parcel.append(bitPattern: value)
        case let .bool(value):
            parcel.append(ValueType.boolean)
            parcel.append(Int32(value ? 1 : 0))
        case let .binder(value):
            parcel.append(ValueType.binder)
            parcel.appendStrongBinder(value)
        case let .charSequence(value):
            parcel.append(ValueType.charSequence)
            try parcel.appendCharSequence(value)
        case let .charSequenceArray(values):
            parcel.append(ValueType.charSequenceArray)
            try parcel.appendCharSequenceArray(values)
        case let .byteArray(value):
            parcel.append(ValueType.byteArray)
            parcel.append(bytes: value)
        case let .stringArray(values):
            parcel.append(ValueType.stringArray)
            Self.writeArray(values, to: &parcel) { parcel, value in
                if let value { parcel.append(value) } else { parcel.appendNullString() }
            }
        case let .intArray(values):
            parcel.append(ValueType.intArray)
            Self.writeArray(values, to: &parcel) { $0.append($1) }
        case let .longArray(values):
            parcel.append(ValueType.longArray)
            Self.writeArray(values, to: &parcel) { $0.append($1) }
        case let .shortArray(values):
            parcel.append(ValueType.shortArray)
            Self.writeArray(values, to: &parcel) { $0.append(Int32($1)) }
        case let .booleanArray(values):
            parcel.append(ValueType.booleanArray)
            Self.writeArray(values, to: &parcel) { $0.append(Int32($1 ? 1 : 0)) }
        case let .charArray(values):
            parcel.append(ValueType.charArray)
            Self.writeArray(values, to: &parcel) { $0.append(Int32($1)) }
        case let .floatArray(values):
            parcel.append(ValueType.floatArray)
            Self.writeArray(values, to: &parcel) { $0.append(bitPattern: $1) }
        case let .doubleArray(values):
            parcel.append(ValueType.doubleArray)
            Self.writeArray(values, to: &parcel) { $0.append(bitPattern: $1) }
        case let .size(width, height):
            parcel.append(ValueType.size)
            parcel.append(width)
            parcel.append(height)
        case let .sizeF(width, height):
            parcel.append(ValueType.sizeF)
            parcel.append(bitPattern: width)
            parcel.append(bitPattern: height)
        case let .sparseBooleanArray(values):
            parcel.append(ValueType.sparseBooleanArray)
            Self.writeArray(values, to: &parcel) {
                $0.append($1.key)
                $0.append(Int32($1.value ? 1 : 0))
            }
        case let .lengthPrefixed(type, bytes):
            guard ValueType.lengthPrefixed.contains(type), bytes.count.isMultiple(of: 4) else {
                throw ParcelError.invalidLength(type)
            }
            parcel.append(type)
            if AndroidRelease.current >= .android13 { parcel.append(Int32(bytes.count)) }
            parcel.appendRaw(bytes)
        }
    }
}

extension Bundle.Value {

    /// The parcelables that can be read inside a bundle or other value on
    /// Android 11 and 12, which give them no length.
    static let knownParcelables: [String: any BinderParcelable.Type] = {
        let types: [any JavaParcelable.Type] = [
            Account.self, ApplicationInfo.self, Bitmap.self, ComponentName.self, Icon.self, Intent.self,
            Notification.Action.self, PendingIntent.self, Person.self, Rect.self, RemoteInput.self, UserHandle.self,
        ]
        var known: [String: any BinderParcelable.Type] = Dictionary(
            uniqueKeysWithValues: types.map { ($0.javaClassName, $0) }
        )
        // Java names the subclass of `Uri`, and reads them all alike.
        for name in ["StringUri", "OpaqueUri", "HierarchicalUri"] { known["android.net.Uri$" + name] = Uri.self }
        return known
    }()

    /// Move past the contents of a value of a type that has no length before
    /// Android 13.
    private static func skip(_ type: Int32, in reader: inout Parcel.Reader) throws {
        func skipParcelable(_ reader: inout Parcel.Reader) throws {
            guard let name = try reader.readString() else { return }
            guard let type = knownParcelables[name] else {
                throw ParcelableClassError(expected: "a known parcelable", actual: name)
            }
            _ = try type.init(from: &reader)
        }
        switch type {
        case ValueType.parcelable:
            try skipParcelable(&reader)
        case ValueType.parcelableArray:
            _ = try reader.readArray { try skipParcelable(&$0) }
        case ValueType.list, ValueType.objectArray:
            _ = try reader.readArray { _ = try Self(from: &$0) }
        case ValueType.map:
            _ = try reader.readArray { _ = try Self(from: &$0); _ = try Self(from: &$0) }
        case ValueType.sparseArray:
            _ = try reader.readArray { _ = try $0.readInt32(); _ = try Self(from: &$0) }
        case ValueType.serializable:
            // The class name, then the serialized object.
            if try reader.readString() != nil { _ = try reader.readBytes() }
        default:
            throw ParcelError.invalidLength(type)
        }
    }
}

private extension Bundle.Value {

    /// `readBundle`: `-1` for null, otherwise a bundle.
    static func readBundle(from reader: inout Parcel.Reader) throws -> Bundle? {
        var peek = reader
        guard try peek.readInt32() != -1 else {
            reader = peek
            return nil
        }
        return try Bundle(from: &reader)
    }

    static func readArray<Element>(
        from reader: inout Parcel.Reader, element: (inout Parcel.Reader) throws -> Element
    ) throws -> [Element]? {
        try reader.readArray(element)
    }

    static func writeArray<Element>(
        _ values: [Element], to parcel: inout Parcel, element: (inout Parcel, Element) -> Void
    ) {
        parcel.append(Int32(values.count))
        for value in values { element(&parcel, value) }
    }
}
