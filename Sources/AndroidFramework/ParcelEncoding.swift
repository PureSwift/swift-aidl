import Binder
import SystemPackage

/// Encodings Java's `Parcel` uses that `Binder` does not provide directly.
extension Parcel {

    /// `writeString8`: the UTF-8 byte count, the bytes and a NUL, padded to
    /// four; `-1` for null.
    mutating func appendString8(_ string: String?) {
        guard let string else {
            append(Int32(-1))
            return
        }
        let utf8 = Array(string.utf8)
        append(Int32(utf8.count))
        appendRaw(utf8 + [0])
    }

    /// The native `writeCString`: the UTF-8 bytes and a NUL, padded to four,
    /// with no length.
    mutating func appendCString(_ string: String) {
        appendRaw(string.utf8.prefix { $0 != 0 } + [0])
    }

    /// `writeIntArray`: a count, then each value; `-1` for null.
    mutating func appendInt32Array(_ values: [Int32]?) {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { append(value) }
    }

    /// `writeStringArray`: a count, then each `String16`; `-1` for null.
    mutating func appendStringArray(_ values: [String?]?) {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values {
            if let value { append(value) } else { appendNullString() }
        }
    }

    /// `writeLongArray`: a count (`-1` for null), then the values.
    mutating func appendInt64Array(_ values: [Int64]?) {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { append(value) }
    }

    /// `writeList` of strings: a count (`-1` for null), then each as
    /// `writeValue` writes a string.
    mutating func appendStringValueList(_ values: [String]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { try Bundle.Value.string(value).write(to: &self) }
    }

    /// `writeString8Array`: a count, then each `String8`; `-1` for null.
    mutating func appendString8Array(_ values: [String?]?) {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { appendString8(value) }
    }

    /// `writeByteArray`: the length and the bytes, or `-1` for null.
    mutating func appendByteArray(_ bytes: [UInt8]?) {
        if let bytes { append(bytes: bytes) } else { append(Int32(-1)) }
    }

    /// `writeBinderList`: a count, then each binder.
    mutating func appendBinderList(_ binders: [any IBinder]) {
        append(Int32(binders.count))
        for binder in binders { appendStrongBinder(binder) }
    }

    /// `writeFloat`: the IEEE 754 bits.
    mutating func appendFloat(_ value: Float) {
        append(bitPattern: value.bitPattern)
    }

    /// `writeDouble`: the IEEE 754 bits.
    mutating func appendDouble(_ value: Double) {
        append(bitPattern: value.bitPattern)
    }

    /// `writeBundle`: the bundle, or `-1` for null.
    mutating func appendBundle(_ bundle: Bundle?) throws {
        guard let bundle else {
            append(Int32(-1))
            return
        }
        try bundle.write(to: &self)
    }

    /// `writeTypedArray` and `writeTypedList`: a count (`-1` for null), then
    /// each element behind a presence marker.
    mutating func appendTypedArray<Element: BinderParcelable>(_ values: [Element]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values {
            append(Int32(1))
            try value.write(to: &self)
        }
    }

    /// `writeTypedArray` of an array that may have null elements.
    mutating func appendSparselyTypedArray<Element: BinderParcelable>(_ values: [Element?]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { try appendPresent(value) }
    }

    /// `writeSparseArray`: a count (`-1` for null), then each key and its
    /// value as `writeValue` writes it, in key order.
    mutating func appendSparseArray(_ values: [Int32: Bundle.Value]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for key in values.keys.sorted() {
            append(key)
            try values[key]!.write(to: &self)
        }
    }

    /// `writeSparseBooleanArray`: a count (`-1` for null), then each key and
    /// its value as `int32`s, in order of the keys.
    mutating func appendSparseBooleanArray(_ values: [Int32: Bool]?) {
        appendSparseIntArray(values?.mapValues { $0 ? 1 : 0 })
    }

    /// `writeSparseIntArray`: a count (`-1` for null), then each key and its
    /// value, in order of the keys.
    mutating func appendSparseIntArray(_ values: [Int32: Int32]?) {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for (key, value) in values.sorted(by: { $0.key < $1.key }) {
            append(key)
            append(value)
        }
    }

    /// `1` and the value, or `0`.
    mutating func appendPresent(_ value: (some BinderParcelable)?) throws {
        guard let value else {
            append(Int32(0))
            return
        }
        append(Int32(1))
        try value.write(to: &self)
    }

    /// `ComponentName.writeToParcel`: the component in place, or a null
    /// string for nil.
    mutating func appendComponentName(_ component: ComponentName?) throws {
        if let component { try component.write(to: &self) } else { appendNullString() }
    }

    /// `writeBlob`: the length, then the native blob. Always in place, which
    /// Java reads at any size within the transaction limit, though it writes
    /// large blobs to shared memory.
    mutating func appendBlob(_ bytes: [UInt8]) {
        append(Int32(bytes.count))
        append(Bitmap.inPlace)
        appendRaw(bytes)
    }

    /// The count, then `writeIntArray`, which has the count again.
    mutating func appendCountedInt32Array(_ values: [Int32]) {
        append(Int32(values.count))
        appendInt32Array(values)
    }

    /// The count, then `writeFloatArray`, which has the count again.
    mutating func appendCountedFloatArray(_ values: [Float]) {
        append(Int32(values.count))
        appendFloatArray(values)
    }

    /// The count, then `writeByteArray`, which has the count again.
    mutating func appendCountedBytes(_ bytes: [UInt8]) {
        append(Int32(bytes.count))
        append(bytes: bytes)
    }

    /// A presence marker, then the string when there is one.
    mutating func appendPresentString(_ string: String?) {
        append(Int32(string == nil ? 0 : 1))
        if let string { append(string) }
    }

    /// Append bytes as they are, zero-padded to four.
    mutating func appendRaw(_ bytes: [UInt8]) {
        var padded = bytes
        padded.append(contentsOf: repeatElement(0, count: (4 - bytes.count % 4) % 4))
        padded.withUnsafeBytes { raw in
            for word in stride(from: 0, to: raw.count, by: 4) {
                append(bitPattern: raw.loadUnaligned(fromByteOffset: word, as: UInt32.self))
            }
        }
    }
}

extension Parcel.Reader {

    /// `readString8`.
    mutating func readString8() throws -> String? {
        let length = try readInt32()
        guard length >= 0 else { return nil }
        guard length < Int32.max else { throw ParcelError.invalidLength(length) }
        let bytes = try read(count: Int(length) + 1)
        return String(decoding: bytes.dropLast(), as: UTF8.self)
    }

    /// The native `readCString`.
    mutating func readCString() throws -> String {
        var bytes = [UInt8]()
        while true {
            let word = try read(count: 4)
            let text = word.prefix { $0 != 0 }
            bytes += text
            if text.count < word.count { return String(decoding: bytes, as: UTF8.self) }
        }
    }

    /// `createIntArray`.
    mutating func readInt32Array() throws -> [Int32]? {
        try readArray { try $0.readInt32() }
    }

    /// `createStringArray`.
    mutating func readStringArray() throws -> [String?]? {
        try readArray { try $0.readString() }
    }

    /// `createLongArray`.
    mutating func readInt64Array() throws -> [Int64]? {
        try readArray { try $0.readInt64() }
    }

    /// `readArrayList` of strings. Any other value throws.
    mutating func readStringValueList() throws -> [String]? {
        try readArray { reader in
            let value = try Bundle.Value(from: &reader)
            guard case let .string(string) = value else {
                throw ParcelableClassError(expected: "java.lang.String", actual: "\(value)")
            }
            return string
        }
    }

    /// `createString8Array`.
    mutating func readString8Array() throws -> [String?]? {
        try readArray { try $0.readString8() }
    }

    /// `readBinderList`: `nil` for a count of `-1`. Refuses null binders.
    mutating func readBinderList() throws -> [any IBinder]? {
        try readArray { reader in
            guard let binder = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
            return binder
        }
    }

    /// `readFloat`.
    mutating func readFloat() throws -> Float {
        Float(bitPattern: try read(bitPattern: UInt32.self))
    }

    /// `readDouble`.
    mutating func readDouble() throws -> Double {
        Double(bitPattern: try read(bitPattern: UInt64.self))
    }

    /// `readBundle`, where `-1` is null.
    mutating func readBundle() throws -> Bundle? {
        var peek = self
        guard try peek.readInt32() != -1 else {
            self = peek
            return nil
        }
        return try Bundle(from: &self)
    }

    /// `readBundle`, throwing where Java does not allow null.
    mutating func readRequiredBundle() throws -> Bundle {
        guard let bundle = try readBundle() else { throw ParcelError.invalidLength(-1) }
        return bundle
    }

    /// `createTypedArray` and `createTypedArrayList`, keeping only the
    /// elements that are present.
    mutating func readTypedArray<Element: BinderParcelable>(_ type: Element.Type) throws -> [Element]? {
        let elements = try readArray { reader -> Element? in
            try reader.readPresent(Element.self)
        }
        return elements?.compactMap { $0 }
    }

    /// `createTypedArray`, keeping the null elements in their places.
    mutating func readSparselyTypedArray<Element: BinderParcelable>(_ type: Element.Type) throws -> [Element?]? {
        try readArray { reader -> Element? in try reader.readPresent(Element.self) }
    }

    /// `readTypedArray` into an array of `count` elements, which throws, as in
    /// Java, when another count was written.
    mutating func readTypedArray<Element: BinderParcelable>(_ type: Element.Type, count: Int) throws -> [Element?] {
        guard let values = try readSparselyTypedArray(Element.self) else { throw ParcelError.invalidLength(-1) }
        guard values.count == count else { throw ParcelError.invalidLength(Int32(values.count)) }
        return values
    }

    /// `readSparseArray`.
    mutating func readSparseArray() throws -> [Int32: Bundle.Value]? {
        try readArray { reader in (try reader.readInt32(), try Bundle.Value(from: &reader)) }
            .map { Dictionary($0, uniquingKeysWith: { _, last in last }) }
    }

    /// `readSparseBooleanArray`.
    mutating func readSparseBooleanArray() throws -> [Int32: Bool]? {
        try readSparseIntArray()?.mapValues { $0 != 0 }
    }

    /// `readSparseIntArray`. The last of two equal keys wins.
    mutating func readSparseIntArray() throws -> [Int32: Int32]? {
        let pairs = try readArray { (try $0.readInt32(), try $0.readInt32()) }
        return pairs.map { Dictionary($0) { $1 } }
    }

    /// `readBlob`: the length, then the native blob, in place or in shared
    /// memory, which is copied and closed.
    mutating func readBlob() throws -> [UInt8] {
        let count = try readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        let type = try readInt32()
        switch type {
        case Bitmap.inPlace:
            return Array(try read(count: Int(count)))
        case Bitmap.sharedMemory, Bitmap.mutableSharedMemory:
            guard let descriptor = try readFileDescriptor() else { throw ParcelError.invalidLength(-1) }
            defer { try? descriptor.close() }
            return try SharedMemory.copy(descriptor, count: Int(count))
        default:
            throw ParcelError.invalidLength(type)
        }
    }

    /// `readIntArray` into an array of the count before it, which must match.
    mutating func readCountedInt32Array() throws -> [Int32] {
        try readCounted { try $0.readInt32Array() }
    }

    /// `readFloatArray` into an array of the count before it, which must match.
    mutating func readCountedFloatArray() throws -> [Float] {
        try readCounted { try $0.readFloatArray() }
    }

    /// `readByteArray` into an array of the count before it, which must match.
    mutating func readCountedBytes() throws -> [UInt8] {
        try readCounted { try $0.readBytes() }
    }

    /// A count, then an array that must have as many elements.
    mutating func readCounted<Element>(_ array: (inout Parcel.Reader) throws -> [Element]?) throws -> [Element] {
        let count = try readInt32()
        guard let values = try array(&self), values.count == count else { throw ParcelError.invalidLength(count) }
        return values
    }

    /// A presence marker, then the value when it is `1`.
    mutating func readPresent<Element: BinderParcelable>(_ type: Element.Type) throws -> Element? {
        try readInt32() != 0 ? try Element(from: &self) : nil
    }

    /// `ComponentName.readFromParcel`, where a null package is no component.
    mutating func readComponentName() throws -> ComponentName? {
        var peek = self
        guard try peek.readString() != nil else {
            self = peek
            return nil
        }
        return try ComponentName(from: &self)
    }

    /// A count (`-1` for null), then that many elements. Grown one element at
    /// a time rather than reserved from a count the sender chose; a short
    /// parcel runs out first.
    mutating func readArray<Element>(_ element: (inout Parcel.Reader) throws -> Element) throws -> [Element]? {
        let count = try readInt32()
        guard count >= 0 else { return nil }
        var values = [Element]()
        for _ in 0 ..< count { values.append(try element(&self)) }
        return values
    }
}
