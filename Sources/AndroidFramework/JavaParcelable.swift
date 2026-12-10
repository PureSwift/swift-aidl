import Binder

/// A parcelable that can be named on the wire by its Java class, as
/// `Parcel.writeParcelable` and ``ParceledListSlice`` name their elements.
public protocol JavaParcelable: BinderParcelable, Sendable {

    /// The Java class name `Parcel.writeParcelableCreator` writes, such as
    /// `"android.content.Intent"`. Nested classes use `$`.
    static var javaClassName: String { get }
}

extension Account: JavaParcelable {
    public static var javaClassName: String { "android.accounts.Account" }
}

extension AppPredictionSessionId: JavaParcelable {
    public static var javaClassName: String { "android.app.prediction.AppPredictionSessionId" }
}

extension AutofillId: JavaParcelable {
    public static var javaClassName: String { "android.view.autofill.AutofillId" }
}

extension BluetoothDevice: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothDevice" }
}

extension Bundle: JavaParcelable {
    public static var javaClassName: String { "android.os.Bundle" }
}

extension ComponentName: JavaParcelable {
    public static var javaClassName: String { "android.content.ComponentName" }
}

extension ActivityInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ActivityInfo" }
}

extension ApplicationInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ApplicationInfo" }
}

extension IntentFilter: JavaParcelable {
    public static var javaClassName: String { "android.content.IntentFilter" }
}

extension ProviderInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ProviderInfo" }
}

extension ResolveInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ResolveInfo" }
}

extension ServiceInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ServiceInfo" }
}

extension Intent: JavaParcelable {
    public static var javaClassName: String { "android.content.Intent" }
}

extension IntentSender: JavaParcelable {
    public static var javaClassName: String { "android.content.IntentSender" }
}

extension PackageInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageInfo" }
}

extension PermissionInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PermissionInfo" }
}

extension InstrumentationInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.InstrumentationInfo" }
}

extension FeatureInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.FeatureInfo" }
}

extension Signature: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.Signature" }
}

extension SigningInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.SigningInfo" }
}

extension ParcelUuid: JavaParcelable {
    public static var javaClassName: String { "android.os.ParcelUuid" }
}

extension PendingIntent: JavaParcelable {
    public static var javaClassName: String { "android.app.PendingIntent" }
}

extension PersistableBundle: JavaParcelable {
    public static var javaClassName: String { "android.os.PersistableBundle" }
}

extension PrintJobId: JavaParcelable {
    public static var javaClassName: String { "android.print.PrintJobId" }
}

extension PrinterId: JavaParcelable {
    public static var javaClassName: String { "android.print.PrinterId" }
}

extension Rect: JavaParcelable {
    public static var javaClassName: String { "android.graphics.Rect" }
}

extension SearchSessionId: JavaParcelable {
    public static var javaClassName: String { "android.app.search.SearchSessionId" }
}

extension SmartspaceSessionId: JavaParcelable {
    public static var javaClassName: String { "android.app.smartspace.SmartspaceSessionId" }
}

extension UsbAccessory: JavaParcelable {
    public static var javaClassName: String { "android.hardware.usb.UsbAccessory" }
}

extension UserInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.UserInfo" }
}

extension UserHandle: JavaParcelable {
    public static var javaClassName: String { "android.os.UserHandle" }
}

extension WorkSource: JavaParcelable {
    public static var javaClassName: String { "android.os.WorkSource" }
}

// MARK: - Parcelable values

public extension Bundle.Value {

    /// `VAL_PARCELABLE`.
    private static let parcelableType: Int32 = 4

    /// A parcelable value, as `Parcel.writeValue` writes one: `VAL_PARCELABLE`,
    /// then, length-prefixed, the Java class name and the fields.
    ///
    /// Binders and file descriptors inside the parcelable are not kept, as for
    /// any length-prefixed value.
    init(parcelable value: some JavaParcelable) throws {
        var parcel = Parcel()
        parcel.append(type(of: value).javaClassName)
        try value.write(to: &parcel)
        self = .lengthPrefixed(type: Self.parcelableType, bytes: parcel.bytes)
    }

    /// Decode a parcelable value as `Element`, or `nil` when the value is not
    /// a parcelable of that Java class.
    func parcelable<Element: JavaParcelable>(as type: Element.Type) throws -> Element? {
        guard case let .lengthPrefixed(valueType, bytes) = self, valueType == Self.parcelableType else { return nil }
        var parcel = Parcel()
        parcel.appendRaw(bytes)
        var reader = parcel.reader()
        guard try reader.readString() == Element.javaClassName else { return nil }
        return try Element(from: &reader)
    }
}
