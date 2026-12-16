import Binder

/// `android.content.pm.SuspendDialogInfo`: what to tell a user who opens a
/// suspended app.
///
/// Matches `SuspendDialogInfo.writeToParcel` for ``AndroidRelease/current``.
/// Android 12 adds ``title`` and ``neutralButtonText``. Java has each text
/// either as a string or as a resource of the app that suspended it.
public struct SuspendDialogInfo: BinderParcelable, Hashable, Sendable {

    /// A drawable resource, or `0`.
    public var iconRes: Int32 = 0

    /// A string resource, or `0`.
    public var titleRes: Int32 = 0

    /// Android 12 and later.
    public var title: String?

    /// A string resource, or `0`.
    public var messageRes: Int32 = 0

    /// `%1$s` stands for the app's name.
    public var message: String?

    /// A string resource, or `0`.
    public var neutralButtonTextRes: Int32 = 0

    /// Android 12 and later.
    public var neutralButtonText: String?

    /// `BUTTON_ACTION_MORE_DETAILS` (`0`) or `BUTTON_ACTION_UNSUSPEND` (`1`).
    public var neutralButtonAction: Int32 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        iconRes = try reader.readInt32()
        titleRes = try reader.readInt32()
        if release >= .android12 { title = try reader.readString() }
        messageRes = try reader.readInt32()
        message = try reader.readString()
        neutralButtonTextRes = try reader.readInt32()
        if release >= .android12 { neutralButtonText = try reader.readString() }
        neutralButtonAction = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(iconRes)
        parcel.append(titleRes)
        if release >= .android12 { parcel.appendOptionalString(title) }
        parcel.append(messageRes)
        parcel.appendOptionalString(message)
        parcel.append(neutralButtonTextRes)
        if release >= .android12 { parcel.appendOptionalString(neutralButtonText) }
        parcel.append(neutralButtonAction)
    }
}
