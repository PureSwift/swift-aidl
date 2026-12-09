import Binder

/// AIDL's untyped `Map` (`java.util.Map` with no type arguments), as Java's
/// `Parcel.writeMap` writes it.
///
/// The layout is an `int32` entry count (`-1` for null), then each key and
/// each value as `writeValue` writes it: a `VAL_*` type tag and the value,
/// the same encoding as ``Bundle``'s values. Keys are usually strings but can
/// be any value, so entries are kept in order as pairs. There is no presence
/// marker; generated bindings read and write a nullable map with
/// ``read(from:)`` and ``write(_:to:)``.
///
/// A typed `Map<String, V>` generates a Swift dictionary instead; this type is
/// only for the untyped form.
public struct Map: BinderParcelable, Sendable, Equatable {

    /// One key and its value.
    public struct Entry: Sendable, Equatable {
        public var key: Bundle.Value
        public var value: Bundle.Value

        public init(key: Bundle.Value, value: Bundle.Value) {
            self.key = key
            self.value = value
        }
    }

    /// The entries, in the order they are written.
    public var entries: [Entry]

    public init(_ entries: [Entry] = []) {
        self.entries = entries
    }

    /// A map with string keys, written in key order.
    public init(_ values: [String: Bundle.Value]) {
        self.init(values.keys.sorted().map { Entry(key: .string($0), value: values[$0]!) })
    }

    /// The value for a string key. Setting `nil` removes the entry.
    public subscript(key: String) -> Bundle.Value? {
        get { entries.first { $0.key == .string(key) }?.value }
        set {
            let index = entries.firstIndex { $0.key == .string(key) }
            switch (index, newValue) {
            case let (index?, value?): entries[index].value = value
            case let (index?, nil): entries.remove(at: index)
            case let (nil, value?): entries.append(Entry(key: .string(key), value: value))
            case (nil, nil): break
            }
        }
    }

    public var isEmpty: Bool {
        entries.isEmpty
    }

    /// Read a map, rejecting a null one.
    public init(from reader: inout Parcel.Reader) throws {
        guard let map = try Self.read(from: &reader) else { throw ParcelError.invalidLength(-1) }
        self = map
    }

    public func write(to parcel: inout Parcel) throws {
        try Self.write(self, to: &parcel)
    }

    /// `readHashMap`: `nil` for a null map.
    public static func read(from reader: inout Parcel.Reader) throws -> Map? {
        try reader.readArray { reader in
            Entry(key: try Bundle.Value(from: &reader), value: try Bundle.Value(from: &reader))
        }.map(Map.init)
    }

    /// `writeMap`: `-1` for a null map.
    public static func write(_ map: Map?, to parcel: inout Parcel) throws {
        guard let map else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(map.entries.count))
        for entry in map.entries {
            try entry.key.write(to: &parcel)
            try entry.value.write(to: &parcel)
        }
    }
}
