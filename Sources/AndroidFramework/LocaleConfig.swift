import Binder

/// `android.app.LocaleConfig`: the languages an app supports. A parcelable
/// since Android 14.
///
/// Matches `LocaleConfig.writeToParcel`, unchanged from Android 14 through
/// 16: the status as an `int32`, then the locales with `writeTypedObject`.
public struct LocaleConfig: BinderParcelable, Hashable, Sendable {

    /// `LocaleConfig.STATUS_*`, such as `STATUS_SUCCESS` (`0`).
    public var status: Int32

    /// Nil unless the status is `STATUS_SUCCESS`.
    public var locales: LocaleList?

    public init(status: Int32 = 0, locales: LocaleList?) {
        self.status = status
        self.locales = locales
    }

    public init(from reader: inout Parcel.Reader) throws {
        status = try reader.readInt32()
        locales = try reader.readPresent(LocaleList.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(status)
        try parcel.appendPresent(locales)
    }
}
