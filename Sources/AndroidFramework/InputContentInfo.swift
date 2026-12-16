import Binder

/// `android.view.inputmethod.InputContentInfo`: an image or other content that
/// a keyboard inserts.
///
/// Matches `InputContentInfo.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct InputContentInfo: BinderParcelable, Sendable {

    /// A `content:` URI.
    public var contentUri: Uri

    /// The user whose content it is.
    public var contentUriOwnerUserId: Int32

    /// What it is, and its MIME types.
    public var description: ClipDescription

    /// A web page for it.
    public var linkUri: Uri?

    /// An `IInputContentUriToken`, which lets the editor read the content. Set
    /// by the system.
    public var uriToken: (any IBinder)?

    public init(
        contentUri: Uri, contentUriOwnerUserId: Int32 = 0, description: ClipDescription, linkUri: Uri? = nil,
        uriToken: (any IBinder)? = nil
    ) {
        self.contentUri = contentUri
        self.contentUriOwnerUserId = contentUriOwnerUserId
        self.description = description
        self.linkUri = linkUri
        self.uriToken = uriToken
    }

    public init(from reader: inout Parcel.Reader) throws {
        contentUri = try Uri(from: &reader)
        contentUriOwnerUserId = try reader.readInt32()
        description = try ClipDescription(from: &reader)
        // `Uri.CREATOR`, where type `0` is no URI.
        var peek = reader
        if try peek.readInt32() != 0 {
            linkUri = try Uri(from: &reader)
        } else {
            reader = peek
        }
        if try reader.readInt32() == 1 { uriToken = try reader.readStrongBinder() }
    }

    public func write(to parcel: inout Parcel) throws {
        try contentUri.write(to: &parcel)
        parcel.append(contentUriOwnerUserId)
        try description.write(to: &parcel)
        if let linkUri { try linkUri.write(to: &parcel) } else { parcel.append(Int32(0)) }
        parcel.append(Int32(uriToken == nil ? 0 : 1))
        if let uriToken { parcel.appendStrongBinder(uriToken) }
    }
}

extension InputContentInfo: Equatable {

    /// Equal when they hold the same binder object and their other fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.contentUri == rhs.contentUri
            && lhs.contentUriOwnerUserId == rhs.contentUriOwnerUserId
            && lhs.description == rhs.description
            && lhs.linkUri == rhs.linkUri
            && lhs.uriToken === rhs.uriToken
    }
}
