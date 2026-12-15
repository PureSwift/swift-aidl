import Binder

/// `android.app.RemoteInput`: text or data a notification action collects from
/// the user before it is sent.
///
/// Matches `RemoteInput.writeToParcel`, unchanged from Android 11 through 16:
/// the result key, the label and choices as `CharSequence`s, the flags, the
/// choice editing mode, the extras, then the allowed data types as an
/// `ArraySet` of strings.
public struct RemoteInput: BinderParcelable, Equatable, Sendable {

    /// The key of the result in the bundle sent with the intent.
    public var resultKey: String?

    /// Shown to the user, such as "Reply".
    public var label: CharSequence?

    /// Replies to choose from.
    public var choices: [CharSequence?]?

    /// `FLAG_ALLOW_FREE_FORM_INPUT` (`1`) by default.
    public var flags: Int32 = 1

    /// `EDIT_CHOICES_BEFORE_SENDING_*`; `0` lets the system decide.
    public var editChoicesBeforeSending: Int32 = 0

    public var extras: Bundle? = Bundle()

    /// The MIME types of data the action accepts.
    public var allowedDataTypes: [String]? = []

    public init(resultKey: String?, label: CharSequence? = nil, choices: [CharSequence?]? = nil) {
        self.resultKey = resultKey
        self.label = label
        self.choices = choices
    }

    public init(from reader: inout Parcel.Reader) throws {
        resultKey = try reader.readString()
        label = try reader.readCharSequence()
        choices = try reader.readArray { try $0.readCharSequence() }
        flags = try reader.readInt32()
        editChoicesBeforeSending = try reader.readInt32()
        extras = try reader.readBundle()
        allowedDataTypes = try reader.readStringValueList()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(resultKey)
        try parcel.appendCharSequence(label)
        try parcel.appendCharSequenceArray(choices)
        parcel.append(flags)
        parcel.append(editChoicesBeforeSending)
        try parcel.appendBundle(extras)
        try parcel.appendStringValueList(allowedDataTypes)
    }
}
