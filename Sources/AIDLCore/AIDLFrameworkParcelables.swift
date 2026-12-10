/// Android framework parcelables with hand-written Swift implementations in
/// the `AndroidFramework` library.
///
/// AOSP declares these as opaque parcelables whose layout lives in Java, so
/// generation needs a manual `BinderParcelable` for each. Passing
/// `frameworkParcelables: true` to ``AIDLCompiler/compile(sourcePath:includePaths:preprocessedPaths:interfaceVersion:interfaceHash:manualParcelables:clientMethods:frameworkParcelables:)``
/// registers every type here and imports ``module`` in the generated source.
public enum AIDLFrameworkParcelables {

    /// The Swift module that implements these types.
    public static let module = "AndroidFramework"

    /// The fully qualified AIDL names implemented in ``module``.
    public static let qualifiedNames: Set<String> = [
        "android.accounts.Account",
        "android.app.NotificationChannel",
        "android.app.PendingIntent",
        "android.app.prediction.AppPredictionSessionId",
        "android.app.search.SearchSessionId",
        "android.app.smartspace.SmartspaceSessionId",
        "android.bluetooth.BluetoothDevice",
        "android.content.AttributionSource",
        "android.content.ComponentName",
        "android.content.Intent",
        "android.content.IntentFilter",
        "android.content.IntentSender",
        "android.content.pm.ActivityInfo",
        "android.content.pm.ApplicationInfo",
        "android.content.pm.Attribution",
        "android.content.pm.ConfigurationInfo",
        "android.content.pm.FeatureGroupInfo",
        "android.content.pm.FeatureInfo",
        "android.content.pm.InstrumentationInfo",
        "android.content.pm.PackageInfo",
        "android.content.pm.ParceledListSlice",
        "android.content.pm.PermissionInfo",
        "android.content.pm.ProviderInfo",
        "android.content.pm.ResolveInfo",
        "android.content.pm.ServiceInfo",
        "android.content.pm.Signature",
        "android.content.pm.SigningInfo",
        "android.content.pm.UserInfo",
        "android.graphics.Rect",
        "android.hardware.usb.UsbAccessory",
        "android.hardware.usb.UsbConfiguration",
        "android.hardware.usb.UsbDevice",
        "android.hardware.usb.UsbEndpoint",
        "android.hardware.usb.UsbInterface",
        "android.media.AudioAttributes",
        "android.net.Uri",
        "android.os.Bundle",
        "android.os.ParcelFileDescriptor",
        "android.os.ParcelUuid",
        "android.os.PersistableBundle",
        "android.os.RemoteCallback",
        "android.os.ResultReceiver",
        "android.os.UserHandle",
        "android.os.VibrationEffect",
        "android.os.WorkSource",
        "android.print.PageRange",
        "android.print.PrintAttributes",
        "android.print.PrintDocumentInfo",
        "android.print.PrintJobId",
        "android.print.PrintJobInfo",
        "android.print.PrinterId",
        "android.view.autofill.AutofillId",
        "android.view.inputmethod.ImeTracker.Token",
        "com.android.ims.internal.uce.common.StatusCode",
        "com.android.internal.infra.AndroidFuture",
        "com.android.internal.inputmethod.InputConnectionCommandHeader",
        "com.android.modules.utils.ParceledListSlice",
        "java.lang.CharSequence",
        "java.util.Map",
    ]
}
