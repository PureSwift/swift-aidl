import Binder

/// `android.content.pm.SigningDetails`: how a package is signed. A top-level
/// parcelable since Android 13.
///
/// Matches `SigningDetails.writeToParcel`, unchanged from Android 13 through
/// 16. ``SigningInfo`` holds one in Java and writes nothing else, so the two
/// have the same layout.
public struct SigningDetails: BinderParcelable, Equatable, Sendable {

    /// The signing details, or `nil` for `SigningDetails.UNKNOWN`.
    public var details: SigningInfo.Details?

    public init(_ details: SigningInfo.Details? = nil) {
        self.details = details
    }

    public init(from reader: inout Parcel.Reader) throws {
        details = try SigningInfo(from: &reader).details
    }

    public func write(to parcel: inout Parcel) throws {
        try SigningInfo(details).write(to: &parcel)
    }
}
