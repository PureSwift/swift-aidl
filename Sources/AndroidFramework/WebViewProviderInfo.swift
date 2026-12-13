import Binder

/// `android.webkit.WebViewProviderInfo`: a package that can provide WebView.
///
/// Matches `WebViewProviderInfo.writeToParcel`, unchanged from Android 11
/// through 16: the package name and description as strings, whether it is
/// available by default and whether it is a fallback, each an `int32` that
/// is set when positive, then its signatures as a typed array.
public struct WebViewProviderInfo: BinderParcelable, Hashable, Sendable {

    public var packageName: String?
    public var description: String?
    public var availableByDefault: Bool
    public var isFallback: Bool

    /// The signatures the package must have; `nil` for any.
    public var signatures: [Signature]?

    public init(
        packageName: String?, description: String?, availableByDefault: Bool = false, isFallback: Bool = false,
        signatures: [Signature]? = nil
    ) {
        self.packageName = packageName
        self.description = description
        self.availableByDefault = availableByDefault
        self.isFallback = isFallback
        self.signatures = signatures
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            packageName: try reader.readString(), description: try reader.readString(),
            availableByDefault: try reader.readInt32() > 0, isFallback: try reader.readInt32() > 0,
            signatures: try reader.readTypedArray(Signature.self)
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.appendOptionalString(description)
        parcel.append(Int32(availableByDefault ? 1 : 0))
        parcel.append(Int32(isFallback ? 1 : 0))
        try parcel.appendTypedArray(signatures)
    }
}
