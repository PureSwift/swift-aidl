import Binder

/// What a biometric prompt shows in place of its description: an
/// `android.hardware.biometrics.PromptContentViewParcelable`. Added in Android
/// 15.
///
/// ``PromptInfo`` writes it with `writeParcelable`, so the Java class name
/// tells which it is.
public enum PromptContentView: Hashable, Sendable {

    /// `PromptVerticalListContentView`: a description above a list. The items
    /// are written first, with `writeList`.
    case verticalList([Item], description: String?)

    /// `PromptContentViewWithMoreOptionsButton`: a description above a button
    /// that closes the prompt to show the app's own options.
    case moreOptionsButton(description: String?)

    /// A `PromptContentItemParcelable`, which is one string.
    public enum Item: Hashable, Sendable {

        /// `PromptContentItemPlainText`.
        case plainText(String?)

        /// `PromptContentItemBulletedText`.
        case bulletedText(String?)
    }

    private static let package = "android.hardware.biometrics."
    private static let verticalListClass = package + "PromptVerticalListContentView"
    private static let moreOptionsClass = package + "PromptContentViewWithMoreOptionsButton"

    /// `readParcelable`: nil for a null class name.
    static func readParcelable(from reader: inout Parcel.Reader) throws -> PromptContentView? {
        switch try reader.readString() {
        case nil:
            return nil
        case verticalListClass:
            let items = try reader.readArray { try Item(from: &$0) }
            return .verticalList(items ?? [], description: try reader.readString())
        case moreOptionsClass:
            return .moreOptionsButton(description: try reader.readString())
        case let name?:
            throw ParcelableClassError(expected: package + "PromptContentViewParcelable", actual: name)
        }
    }

    /// `writeParcelable`.
    static func write(_ view: PromptContentView?, to parcel: inout Parcel) throws {
        switch view {
        case nil:
            parcel.appendNullString()
        case let .verticalList(items, description):
            parcel.append(verticalListClass)
            parcel.append(Int32(items.count))
            for item in items { try item.write(to: &parcel) }
            parcel.appendOptionalString(description)
        case let .moreOptionsButton(description):
            parcel.append(moreOptionsClass)
            parcel.appendOptionalString(description)
        }
    }
}

extension PromptContentView.Item {

    private static let plainTextClass = "android.hardware.biometrics.PromptContentItemPlainText"
    private static let bulletedTextClass = "android.hardware.biometrics.PromptContentItemBulletedText"

    /// `readValue` of a parcelable.
    init(from reader: inout Parcel.Reader) throws {
        let value = try Bundle.Value(from: &reader)
        guard case .lengthPrefixed(type: Bundle.Value.parcelableType, let bytes) = value else {
            throw ParcelableClassError(expected: "PromptContentItemParcelable", actual: "\(value)")
        }
        var item = Parcel(bytes: bytes).reader()
        switch try item.readString() {
        case Self.plainTextClass: self = .plainText(try item.readString())
        case Self.bulletedTextClass: self = .bulletedText(try item.readString())
        case let name: throw ParcelableClassError(expected: "PromptContentItemParcelable", actual: name ?? "null")
        }
    }

    /// `writeValue` of a parcelable.
    func write(to parcel: inout Parcel) throws {
        var item = Parcel()
        switch self {
        case let .plainText(text):
            item.append(Self.plainTextClass)
            item.appendOptionalString(text)
        case let .bulletedText(text):
            item.append(Self.bulletedTextClass)
            item.appendOptionalString(text)
        }
        try Bundle.Value.lengthPrefixed(type: Bundle.Value.parcelableType, bytes: item.bytes).write(to: &parcel)
    }
}
