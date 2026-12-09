import AndroidFramework
import Binder
import Testing

/// `Bundle` as `BaseBundle.writeToParcelInner` and `Parcel.writeValue` write it.
@Suite struct BundleTests {

    @Test func emptyBundleIsZero() throws {
        var parcel = Parcel()
        try Bundle().write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(0))
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Bundle(from: &reader).isEmpty)
    }

    @Test func matchesJavaLayout() throws {
        var parcel = Parcel()
        try Bundle(["b": .string("x"), "a": .int(5)]).write(to: &parcel)

        var map = Parcel()
        map.append(Int32(2))
        map.append("a")
        map.append(Int32(1))  // VAL_INTEGER
        map.append(Int32(5))
        map.append("b")
        map.append(Int32(0))  // VAL_STRING
        map.append("x")
        var expected = Parcel()
        expected.append(Int32(map.count))
        expected.append(Int32(0x4C44_4E42))  // 'BNDL'
        #expect(Array(parcel.bytes.prefix(8)) == expected.bytes)
        #expect(Array(parcel.bytes.dropFirst(8)) == map.bytes)
    }

    @Test func everyValueRoundTrips() throws {
        let token = BinderStub(descriptor: "com.example.IToken")
        let bundle = Bundle([
            "null": .null,
            "string": .string("héllo"),
            "int": .int(-7),
            "long": .long(1 << 40),
            "short": .short(-2),
            "byte": .byte(-1),
            "char": .char(0x263A),
            "float": .float(1.5),
            "double": .double(-0.25),
            "bool": .bool(true),
            "bundle": .bundle(Bundle(["inner": .binder(token)])),
            "persistable": .persistableBundle(Bundle(["n": .long(3)])),
            "binder": .binder(token),
            "nullBinder": .binder(nil),
            "text": .charSequence("plain ✓"),
            "nullText": .charSequence(nil),
            "texts": .charSequenceArray(["a", nil]),
            "bytes": .byteArray([1, 2, 3]),
            "strings": .stringArray(["a", nil, "c"]),
            "ints": .intArray([1, -1]),
            "longs": .longArray([Int64.max]),
            "shorts": .shortArray([Int16.min]),
            "bools": .booleanArray([true, false]),
            "chars": .charArray([0x41]),
            "floats": .floatArray([0.5]),
            "doubles": .doubleArray([2.5]),
            "size": .size(width: 640, height: 480),
            "sizeF": .sizeF(width: 1.5, height: 2.5),
            "sparse": .sparseBooleanArray([.init(key: 3, value: true)]),
            "parcelable": .lengthPrefixed(type: 4, bytes: [1, 0, 0, 0, 2, 0, 0, 0]),
        ])
        var parcel = Parcel()
        parcel.append(Int32(99))
        try bundle.write(to: &parcel)
        parcel.append(Int32(42))
        // Both binders are kernel objects recorded where they were written.
        #expect(parcel.objectOffsets.count == 2)

        var reader = parcel.reader()
        _ = try reader.readInt32()
        let decoded = try Bundle(from: &reader)
        #expect(decoded == bundle)
        #expect(try reader.readInt32() == 42)
        guard case let .binder(binder)? = decoded["binder"],
              case let .bundle(inner)? = decoded["bundle"], case let .binder(nested)? = inner["inner"] else {
            Issue.record("binders missing")
            return
        }
        #expect(binder === token)
        #expect(nested === token)
    }

    @Test func plainTextIsString8() throws {
        var parcel = Parcel()
        try Bundle(["t": .charSequence("hi")]).write(to: &parcel)
        var reader = parcel.reader()
        _ = try reader.read(count: 12)  // length, magic, count
        _ = try reader.readString()
        #expect(try reader.readInt32() == 10)  // VAL_CHARSEQUENCE
        #expect(try reader.readInt32() == 1)   // unstyled
        #expect(try reader.readInt32() == 2)   // UTF-8 bytes
        #expect(Array(try reader.read(count: 3)) == [0x68, 0x69, 0])
        #expect(reader.isAtEnd)
    }

    @Test func readsNativeBundles() throws {
        var parcel = Parcel()
        try Bundle(["k": .bool(false)]).write(to: &parcel)
        var bytes = parcel.bytes
        bytes[4] = 0x44  // 'BNDN'
        var native = Parcel()
        for word in stride(from: 0, to: bytes.count, by: 4) {
            native.append(bitPattern: bytes[word ..< word + 4].withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) })
        }
        var reader = native.reader()
        #expect(try Bundle(from: &reader) == Bundle(["k": .bool(false)]))
    }

    @Test func rejectsWhatCannotBeRead() {
        var badMagic = Parcel()
        badMagic.append(Int32(4))
        badMagic.append(Int32(0x1234_5678))
        badMagic.append(Int32(0))
        #expect(throws: ParcelError.self) { try read(badMagic) }

        var unaligned = Parcel()
        unaligned.append(Int32(6))
        #expect(throws: ParcelError.self) { try read(unaligned) }

        // Styled text: kind 0, whose spans need Java to skip.
        #expect(throws: ParcelError.self) { try read(oneValue { $0.append(Int32(10)); $0.append(Int32(0)) }) }

        // An unknown type tag.
        #expect(throws: ParcelError.self) { try read(oneValue { $0.append(Int32(99)) }) }

        // A count far beyond the parcel fails instead of allocating.
        #expect(throws: ParcelError.self) { try read(oneValue { $0.append(Int32(18)); $0.append(Int32.max) }) }
    }

    private func oneValue(_ value: (inout Parcel) -> Void) -> Parcel {
        var map = Parcel()
        map.append(Int32(1))
        map.append("k")
        value(&map)
        var parcel = Parcel()
        parcel.append(Int32(map.count))
        parcel.append(Int32(0x4C44_4E42))
        for word in stride(from: 0, to: map.bytes.count, by: 4) {
            parcel.append(bitPattern: map.bytes[word ..< word + 4].withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) })
        }
        return parcel
    }

    private func read(_ parcel: Parcel) throws -> Bundle {
        var reader = parcel.reader()
        return try Bundle(from: &reader)
    }
}
