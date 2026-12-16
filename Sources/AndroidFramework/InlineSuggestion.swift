import Binder

/// `android.view.inputmethod.InlineSuggestion`: an autofill suggestion for a
/// keyboard to show.
///
/// Matches `InlineSuggestion.writeToParcel`, unchanged from Android 11 through
/// 16. The flags before the fields can also say that Java had a callback or a
/// tooltip view, which it never sends; reading ignores them.
public struct InlineSuggestion: BinderParcelable, Sendable {

    public var info: InlineSuggestionInfo

    /// An `IInlineContentProvider`, which makes the suggestion's view.
    public var contentProvider: (any IBinder)?

    public init(info: InlineSuggestionInfo, contentProvider: (any IBinder)? = nil) {
        self.info = info
        self.contentProvider = contentProvider
    }

    private static let providerBit: Int32 = 0x2

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        let bits = try reader.readInt32()
        // Java fails on null.
        guard let info = try reader.readPresent(InlineSuggestionInfo.self) else { throw ParcelError.invalidLength(-1) }
        self.info = info
        if bits & Self.providerBit != 0 { contentProvider = try reader.readStrongBinder() }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(contentProvider == nil ? 0 : Self.providerBit)
        try parcel.appendPresent(info)
        if let contentProvider { parcel.appendStrongBinder(contentProvider) }
    }
}

extension InlineSuggestion: Equatable {

    /// Equal when they hold the same binder object and their other fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.info == rhs.info
            && lhs.contentProvider === rhs.contentProvider
    }
}
