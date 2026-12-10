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

extension Intent: JavaParcelable {
    public static var javaClassName: String { "android.content.Intent" }
}

extension IntentSender: JavaParcelable {
    public static var javaClassName: String { "android.content.IntentSender" }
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

extension UserHandle: JavaParcelable {
    public static var javaClassName: String { "android.os.UserHandle" }
}

extension WorkSource: JavaParcelable {
    public static var javaClassName: String { "android.os.WorkSource" }
}
