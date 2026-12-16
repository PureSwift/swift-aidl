import Binder

/// `android.hardware.input.KeyGlyphMap`: the pictures on a keyboard's keys, and
/// the shortcuts it has built in.
///
/// Matches `KeyGlyphMap.writeToParcel` in Android 16, which added it: the
/// component by Java class name, the two glyph maps as `SparseIntArray`s, then
/// the function row and the shortcuts, each with its count written twice.
public struct KeyGlyphMap: BinderParcelable, Equatable, Sendable {

    /// The receiver whose package has the glyphs.
    public var componentName: ComponentName

    /// Drawable resource IDs by `KeyEvent.KEYCODE_*`.
    public var keyGlyphs: [Int32: Int32]

    /// Drawable resource IDs by `KeyEvent.META_*`.
    public var modifierGlyphs: [Int32: Int32]

    /// The `KeyEvent.KEYCODE_*` of each key in the top row.
    public var functionRowKeys: [Int32]

    /// The `KeyEvent.KEYCODE_*` that the keyboard sends for a combination.
    public var hardwareShortcuts: [KeyCombination: Int32]

    /// `KeyGlyphMap.KeyCombination`: a key, pressed with modifiers.
    public struct KeyCombination: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.hardware.input.KeyGlyphMap$KeyCombination" }

        /// `KeyEvent.META_*`.
        public var modifierState: Int32

        /// `KeyEvent.KEYCODE_*`.
        public var keyCode: Int32

        public init(modifierState: Int32, keyCode: Int32) {
            self.modifierState = modifierState
            self.keyCode = keyCode
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(modifierState: try reader.readInt32(), keyCode: try reader.readInt32())
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(modifierState)
            parcel.append(keyCode)
        }
    }

    public init(
        componentName: ComponentName, keyGlyphs: [Int32: Int32] = [:], modifierGlyphs: [Int32: Int32] = [:],
        functionRowKeys: [Int32] = [], hardwareShortcuts: [KeyCombination: Int32] = [:]
    ) {
        self.componentName = componentName
        self.keyGlyphs = keyGlyphs
        self.modifierGlyphs = modifierGlyphs
        self.functionRowKeys = functionRowKeys
        self.hardwareShortcuts = hardwareShortcuts
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let component = try reader.readParcelable(ComponentName.self) else { throw ParcelError.invalidLength(-1) }
        self.init(
            componentName: component, keyGlyphs: try Self.readGlyphs(from: &reader),
            modifierGlyphs: try Self.readGlyphs(from: &reader)
        )
        // Java throws when the array is not of the size before it.
        let count = try reader.readInt32()
        functionRowKeys = try reader.readInt32Array() ?? []
        guard functionRowKeys.count == Int(count) else { throw ParcelError.invalidLength(count) }
        // Only how much room to make.
        _ = try reader.readInt32()
        for entry in try Map.read(from: &reader)?.entries ?? [] {
            guard let keys = try entry.key.parcelable(as: KeyCombination.self), case let .int(keyCode) = entry.value else {
                throw ParcelableClassError(expected: KeyCombination.javaClassName, actual: "\(entry.key)")
            }
            hardwareShortcuts[keys] = keyCode
        }
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(componentName)
        Self.write(keyGlyphs, to: &parcel)
        Self.write(modifierGlyphs, to: &parcel)
        parcel.append(Int32(functionRowKeys.count))
        parcel.appendInt32Array(functionRowKeys)
        // Java writes these in hash order, which a reader cannot rely on.
        let shortcuts = hardwareShortcuts.sorted {
            ($0.key.modifierState, $0.key.keyCode) < ($1.key.modifierState, $1.key.keyCode)
        }
        parcel.append(Int32(shortcuts.count))
        try Map(shortcuts.map { Map.Entry(key: try Bundle.Value(parcelable: $0.key), value: .int($0.value)) })
            .write(to: &parcel)
    }

    /// `writeSparseIntArray`, which is in order of key.
    private static func write(_ glyphs: [Int32: Int32], to parcel: inout Parcel) {
        parcel.append(Int32(glyphs.count))
        for (key, glyph) in glyphs.sorted(by: { $0.key < $1.key }) {
            parcel.append(key)
            parcel.append(glyph)
        }
    }

    /// `readSparseIntArray`: a negative count is null.
    private static func readGlyphs(from reader: inout Parcel.Reader) throws -> [Int32: Int32] {
        var glyphs = [Int32: Int32]()
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            let key = try reader.readInt32()
            glyphs[key] = try reader.readInt32()
        }
        return glyphs
    }
}
