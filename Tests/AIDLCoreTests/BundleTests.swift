@testable import AndroidFramework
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

        // Text styled with a span Java does not have.
        #expect(throws: CharSequence.UnknownSpanError(type: 99)) {
            try read(oneValue { $0.append(Int32(10)); $0.append(Int32(0)); $0.appendString8("a"); $0.append(Int32(99)) })
        }

        // An unknown type tag.
        #expect(throws: ParcelError.self) { try read(oneValue { $0.append(Int32(99)) }) }

        // A count far beyond the parcel fails instead of allocating.
        #expect(throws: ParcelError.self) { try read(oneValue { $0.append(Int32(18)); $0.append(Int32.max) }) }
    }

    /// Before Android 13 parcelables and containers have no length, so they
    /// are read by decoding them.
    @Test(arguments: AndroidRelease.allCases)
    func containersMatchJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let hasLength = release >= .android13
            var account = Parcel()
            account.append("android.accounts.Account")
            try Account(name: "a", type: "t").write(to: &account)
            var list = Parcel()
            list.append(Int32(2))
            list.append(Int32(1)); list.append(Int32(7))  // an integer
            list.append(Int32(4))  // a parcelable
            if hasLength { list.append(Int32(account.bytes.count)) }
            list.appendRaw(account.bytes)
            var map = Parcel()
            map.append(Int32(1))
            map.append(Int32(0)); map.append("key"); map.append(Int32(9)); map.append(Int32(1))
            var sparse = Parcel()
            sparse.append(Int32(1))
            sparse.append(Int32(5)); sparse.append(Int32(1)); sparse.append(Int32(8))
            var array = Parcel()
            array.append(Int32(2)); array.appendRaw(account.bytes); array.appendNullString()
            var serializable = Parcel()
            serializable.append("java.util.Date"); serializable.append(bytes: [0xAC, 0xED, 0])

            for (type, contents): (Int32, Parcel) in [
                (4, account), (11, list), (2, map), (12, sparse), (16, array), (17, list), (21, serializable),
            ] {
                let parcel = oneValue {
                    $0.append(type)
                    if hasLength { $0.append(Int32(contents.bytes.count)) }
                    $0.appendRaw(contents.bytes)
                }
                let bundle = try read(parcel)
                #expect(bundle == Bundle(["k": .lengthPrefixed(type: type, bytes: contents.bytes)]))
                var written = Parcel()
                try bundle.write(to: &written)
                #expect(written.bytes == parcel.bytes)
            }
        }
    }

    @Test func unknownParcelablesNeedALength() throws {
        var contents = Parcel()
        contents.append("com.example.Custom")
        contents.append(Int32(3))
        try AndroidRelease.$scoped.withValue(.android12) {
            #expect(throws: ParcelableClassError(expected: "a known parcelable", actual: "com.example.Custom")) {
                try read(oneValue { $0.append(Int32(4)); $0.appendRaw(contents.bytes) })
            }
        }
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
