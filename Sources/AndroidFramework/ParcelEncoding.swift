import Binder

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

    /// `TextUtils.writeToParcel` for unstyled text: `1`, then the text as a
    /// `String8`.
    mutating func appendCharSequence(_ text: String?) {
        append(Int32(1))
        appendString8(text)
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

    /// `TextUtils.CHAR_SEQUENCE_CREATOR` for unstyled text. Styled text (kind
    /// `0`) is followed by spans that cannot be skipped without decoding each
    /// span type, so it is rejected.
    mutating func readCharSequence() throws -> String? {
        let kind = try readInt32()
        guard kind == 1 else { throw ParcelError.invalidLength(kind) }
        return try readString8()
    }

    /// `createIntArray`.
    mutating func readInt32Array() throws -> [Int32]? {
        try readArray { try $0.readInt32() }
    }

    /// `createStringArray`.
    mutating func readStringArray() throws -> [String?]? {
        try readArray { try $0.readString() }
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
