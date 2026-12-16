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

extension PageRange: JavaParcelable {
    public static var javaClassName: String { "android.print.PageRange" }
}

extension PrintAttributes: JavaParcelable {
    public static var javaClassName: String { "android.print.PrintAttributes" }
}

extension PrintDocumentInfo: JavaParcelable {
    public static var javaClassName: String { "android.print.PrintDocumentInfo" }
}

extension PrintJobInfo: JavaParcelable {
    public static var javaClassName: String { "android.print.PrintJobInfo" }
}

extension NotificationChannel: JavaParcelable {
    public static var javaClassName: String { "android.app.NotificationChannel" }
}

extension AudioAttributes: JavaParcelable {
    public static var javaClassName: String { "android.media.AudioAttributes" }
}

extension VibrationEffect: JavaParcelable {
    public static var javaClassName: String { "android.os.VibrationEffect" }
}

extension UsbDevice: JavaParcelable {
    public static var javaClassName: String { "android.hardware.usb.UsbDevice" }
}

extension UsbConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.hardware.usb.UsbConfiguration" }
}

extension UsbInterface: JavaParcelable {
    public static var javaClassName: String { "android.hardware.usb.UsbInterface" }
}

extension UsbEndpoint: JavaParcelable {
    public static var javaClassName: String { "android.hardware.usb.UsbEndpoint" }
}

extension ActivityManager.RunningTaskInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.ActivityManager$RunningTaskInfo" }
}

extension ActivityManager.TaskDescription: JavaParcelable {
    public static var javaClassName: String { "android.app.ActivityManager$TaskDescription" }
}

extension AppCompatTaskInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.AppCompatTaskInfo" }
}

extension CameraCompatTaskInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.CameraCompatTaskInfo" }
}

extension ColorStateList: JavaParcelable {
    public static var javaClassName: String { "android.content.res.ColorStateList" }
}

extension Configuration: JavaParcelable {
    public static var javaClassName: String { "android.content.res.Configuration" }
}

extension Icon: JavaParcelable {
    public static var javaClassName: String { "android.graphics.drawable.Icon" }
}

extension LocaleList: JavaParcelable {
    public static var javaClassName: String { "android.os.LocaleList" }
}

extension LocusId: JavaParcelable {
    public static var javaClassName: String { "android.content.LocusId" }
}

extension PictureInPictureParams: JavaParcelable {
    public static var javaClassName: String { "android.app.PictureInPictureParams" }
}

extension Point: JavaParcelable {
    public static var javaClassName: String { "android.graphics.Point" }
}

extension RemoteAction: JavaParcelable {
    public static var javaClassName: String { "android.app.RemoteAction" }
}

extension WindowConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.app.WindowConfiguration" }
}

extension WindowContainerToken: JavaParcelable {
    public static var javaClassName: String { "android.window.WindowContainerToken" }
}

extension Bitmap: JavaParcelable {
    public static var javaClassName: String { "android.graphics.Bitmap" }
}

extension Gainmap: JavaParcelable {
    public static var javaClassName: String { "android.graphics.Gainmap" }
}

extension RectF: JavaParcelable {
    public static var javaClassName: String { "android.graphics.RectF" }
}

extension VersionedPackage: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.VersionedPackage" }
}

extension TextClassificationSessionId: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextClassificationSessionId" }
}

extension WifiSsid: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiSsid" }
}

extension Region: JavaParcelable {
    public static var javaClassName: String { "android.graphics.Region" }
}

extension MagnificationSpec: JavaParcelable {
    public static var javaClassName: String { "android.view.MagnificationSpec" }
}

extension SyncableFlag: JavaParcelable {
    public static var javaClassName: String { "android.flags.SyncableFlag" }
}

extension TextAttribute: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.TextAttribute" }
}

extension AutofillValue: JavaParcelable {
    public static var javaClassName: String { "android.view.autofill.AutofillValue" }
}

extension WallpaperColors: JavaParcelable {
    public static var javaClassName: String { "android.app.WallpaperColors" }
}

extension HdmiDeviceInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.hdmi.HdmiDeviceInfo" }
}

extension InputMethodSubtype: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InputMethodSubtype" }
}

extension NotificationChannelGroup: JavaParcelable {
    public static var javaClassName: String { "android.app.NotificationChannelGroup" }
}

extension KeySet: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.KeySet" }
}

extension Query: JavaParcelable {
    public static var javaClassName: String { "android.app.search.Query" }
}

extension BluetoothHapPresetInfo: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothHapPresetInfo" }
}

extension HubEndpointInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.contexthub.HubEndpointInfo" }
}

extension HubServiceInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.contexthub.HubServiceInfo" }
}

extension AmbientContextEventRequest: JavaParcelable {
    public static var javaClassName: String { "android.app.ambientcontext.AmbientContextEventRequest" }
}

extension DomainSet: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.verify.domain.DomainSet" }
}

extension MacAddress: JavaParcelable {
    public static var javaClassName: String { "android.net.MacAddress" }
}

extension BluetoothLeScanResult: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.ScanResult" }
}

extension WifiScanResult: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.ScanResult" }
}

extension MloLink: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.MloLink" }
}

extension SoftApConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.SoftApConfiguration" }
}

extension OuiKeyedData: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.OuiKeyedData" }
}

extension LinkAddress: JavaParcelable {
    public static var javaClassName: String { "android.net.LinkAddress" }
}

extension ProxyInfo: JavaParcelable {
    public static var javaClassName: String { "android.net.ProxyInfo" }
}

extension StaticIpConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.net.StaticIpConfiguration" }
}

extension IpConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.net.IpConfiguration" }
}

extension SecurityParams: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.SecurityParams" }
}

extension WifiEnterpriseConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiEnterpriseConfig" }
}

extension WifiConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiConfiguration" }
}

extension WindowContainerTransaction: JavaParcelable {
    public static var javaClassName: String { "android.window.WindowContainerTransaction" }
}

extension Insets: JavaParcelable {
    public static var javaClassName: String { "android.graphics.Insets" }
}

extension KeyguardState: JavaParcelable {
    public static var javaClassName: String { "android.window.KeyguardState" }
}

extension TaskFragmentAnimationParams: JavaParcelable {
    public static var javaClassName: String { "android.window.TaskFragmentAnimationParams" }
}

extension TaskFragmentOrganizerToken: JavaParcelable {
    public static var javaClassName: String { "android.window.TaskFragmentOrganizerToken" }
}

extension TaskFragmentCreationParams: JavaParcelable {
    public static var javaClassName: String { "android.window.TaskFragmentCreationParams" }
}

extension TaskFragmentOperation: JavaParcelable {
    public static var javaClassName: String { "android.window.TaskFragmentOperation" }
}

extension InsetsFrameProvider: JavaParcelable {
    public static var javaClassName: String { "android.view.InsetsFrameProvider" }
}

extension BluetoothLeBroadcastMetadata: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeBroadcastMetadata" }
}

extension BluetoothLeBroadcastSubgroup: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeBroadcastSubgroup" }
}

extension BluetoothLeBroadcastChannel: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeBroadcastChannel" }
}

extension BluetoothLeAudioCodecConfigMetadata: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeAudioCodecConfigMetadata" }
}

extension BluetoothLeAudioContentMetadata: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeAudioContentMetadata" }
}

extension AssociationInfo: JavaParcelable {
    public static var javaClassName: String { "android.companion.AssociationInfo" }
}

extension AssociatedDevice: JavaParcelable {
    public static var javaClassName: String { "android.companion.AssociatedDevice" }
}

extension DeviceId: JavaParcelable {
    public static var javaClassName: String { "android.companion.DeviceId" }
}

extension ShortcutInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ShortcutInfo" }
}

extension Person: JavaParcelable {
    public static var javaClassName: String { "android.app.Person" }
}

extension UsageEvents: JavaParcelable {
    public static var javaClassName: String { "android.app.usage.UsageEvents" }
}

extension UsageEventsQuery: JavaParcelable {
    public static var javaClassName: String { "android.app.usage.UsageEventsQuery" }
}

extension ClipData: JavaParcelable {
    public static var javaClassName: String { "android.content.ClipData" }
}

extension ClipDescription: JavaParcelable {
    public static var javaClassName: String { "android.content.ClipDescription" }
}

extension TextLinks: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextLinks" }
}

extension VoiceInteractor.Prompt: JavaParcelable {
    public static var javaClassName: String { "android.app.VoiceInteractor$Prompt" }
}

extension VoiceInteractor.PickOptionRequest.Option: JavaParcelable {
    public static var javaClassName: String { "android.app.VoiceInteractor$PickOptionRequest$Option" }
}

extension Time: JavaParcelable {
    public static var javaClassName: String { "android.hardware.display.Time" }
}

extension SensorPropertiesInternal: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.SensorPropertiesInternal" }
}

extension ComponentInfoInternal: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.ComponentInfoInternal" }
}

extension Face: JavaParcelable {
    public static var javaClassName: String { "android.hardware.face.Face" }
}

extension LightState: JavaParcelable {
    public static var javaClassName: String { "android.hardware.lights.LightState" }
}

/// Java writes the subclass, `RadioManager$FmBandConfig` or
/// `RadioManager$AmBandConfig`; `BandConfig`'s creator reads either.
extension RadioManager.BandConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.radio.RadioManager$BandConfig" }
}

extension Network: JavaParcelable {
    public static var javaClassName: String { "android.net.Network" }
}

extension SoundTrigger.GenericSoundModel: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$GenericSoundModel" }
}

extension WifiP2pInfo: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.p2p.WifiP2pInfo" }
}

extension SharedMemory: JavaParcelable {
    public static var javaClassName: String { "android.os.SharedMemory" }
}

extension SubscriptionPlan: JavaParcelable {
    public static var javaClassName: String { "android.telephony.SubscriptionPlan" }
}

extension KeyEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.KeyEvent" }
}

extension VerifyCredentialResponse: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.widget.VerifyCredentialResponse" }
}

extension RecurrenceRule: JavaParcelable {
    public static var javaClassName: String { "android.util.RecurrenceRule" }
}

extension LockscreenCredential: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.widget.LockscreenCredential" }
}

extension WifiP2pGroup: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.p2p.WifiP2pGroup" }
}

extension WifiP2pDevice: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.p2p.WifiP2pDevice" }
}

extension Fingerprint: JavaParcelable {
    public static var javaClassName: String { "android.hardware.fingerprint.Fingerprint" }
}

extension Temperature: JavaParcelable {
    public static var javaClassName: String { "android.os.Temperature" }
}

extension ResolverTarget: JavaParcelable {
    public static var javaClassName: String { "android.service.resolver.ResolverTarget" }
}

extension HotwordRejectedResult: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.HotwordRejectedResult" }
}

extension FaceSensorPropertiesInternal: JavaParcelable {
    public static var javaClassName: String { "android.hardware.face.FaceSensorPropertiesInternal" }
}

extension NanoAppMessage: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.NanoAppMessage" }
}

extension KeyboardLayout: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.KeyboardLayout" }
}

extension StorageStats: JavaParcelable {
    public static var javaClassName: String { "android.app.usage.StorageStats" }
}

extension Condition: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.Condition" }
}

extension WebViewProviderInfo: JavaParcelable {
    public static var javaClassName: String { "android.webkit.WebViewProviderInfo" }
}

extension Suggestion: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.suggestions.Suggestion" }
}

extension Adjustment: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.Adjustment" }
}

extension WallpaperInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.WallpaperInfo" }
}

extension OverlayInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.om.OverlayInfo" }
}

extension SyncRequest: JavaParcelable {
    public static var javaClassName: String { "android.content.SyncRequest" }
}

extension ContentCaptureOptions: JavaParcelable {
    public static var javaClassName: String { "android.content.ContentCaptureOptions" }
}

extension FaceAuthenticateOptions: JavaParcelable {
    public static var javaClassName: String { "android.hardware.face.FaceAuthenticateOptions" }
}

extension BluetoothHeadsetClientCall: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothHeadsetClientCall" }
}

extension BatterySaverPolicyConfig: JavaParcelable {
    public static var javaClassName: String { "android.os.BatterySaverPolicyConfig" }
}

extension ContextHubInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.ContextHubInfo" }
}

extension DeviceStateInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.devicestate.DeviceStateInfo" }
}

extension GetCredentialRequest: JavaParcelable {
    public static var javaClassName: String { "android.credentials.GetCredentialRequest" }
}

extension AdvertiseData: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.AdvertiseData" }
}

extension BluetoothGattService: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothGattService" }
}

extension AutomaticZenRule: JavaParcelable {
    public static var javaClassName: String { "android.app.AutomaticZenRule" }
}

extension ZenPolicy: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.ZenPolicy" }
}

extension ZenDeviceEffects: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.ZenDeviceEffects" }
}

extension NotificationManager.Policy: JavaParcelable {
    public static var javaClassName: String { "android.app.NotificationManager$Policy" }
}

extension CursorAnchorInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.CursorAnchorInfo" }
}

extension SparseRectFArray: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.SparseRectFArray" }
}

extension WifiScanner.ScanSettings: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiScanner$ScanSettings" }
}

extension SliceSpec: JavaParcelable {
    public static var javaClassName: String { "android.app.slice.SliceSpec" }
}

extension UnixEpochTime: JavaParcelable {
    public static var javaClassName: String { "android.app.time.UnixEpochTime" }
}

extension ManualTimeZoneSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.app.timezonedetector.ManualTimeZoneSuggestion" }
}

extension SyncAdapterType: JavaParcelable {
    public static var javaClassName: String { "android.content.SyncAdapterType" }
}

extension SyncInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.SyncInfo" }
}

extension ModuleInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ModuleInfo" }
}

extension InputDeviceIdentifier: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.InputDeviceIdentifier" }
}

extension TouchCalibration: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.TouchCalibration" }
}

extension Light: JavaParcelable {
    public static var javaClassName: String { "android.hardware.lights.Light" }
}

extension CoolingDevice: JavaParcelable {
    public static var javaClassName: String { "android.os.CoolingDevice" }
}

extension ParcelDuration: JavaParcelable {
    public static var javaClassName: String { "android.os.ParcelDuration" }
}

extension DiskInfo: JavaParcelable {
    public static var javaClassName: String { "android.os.storage.DiskInfo" }
}

extension TextInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.textservice.TextInfo" }
}

extension CompletionInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.CompletionInfo" }
}

extension GameState: JavaParcelable {
    public static var javaClassName: String { "android.app.GameState" }
}

extension RemoteLockscreenValidationResult: JavaParcelable {
    public static var javaClassName: String { "android.app.RemoteLockscreenValidationResult" }
}

extension AppPredictionContext: JavaParcelable {
    public static var javaClassName: String { "android.app.prediction.AppPredictionContext" }
}

extension SearchContext: JavaParcelable {
    public static var javaClassName: String { "android.app.search.SearchContext" }
}

extension SearchTargetEvent: JavaParcelable {
    public static var javaClassName: String { "android.app.search.SearchTargetEvent" }
}

extension SmartspaceConfig: JavaParcelable {
    public static var javaClassName: String { "android.app.smartspace.SmartspaceConfig" }
}

extension SelectionsRequest: JavaParcelable {
    public static var javaClassName: String { "android.app.contentsuggestions.SelectionsRequest" }
}

extension VirtualKeyEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualKeyEvent" }
}

extension WalletServiceEventListenerRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.quickaccesswallet.WalletServiceEventListenerRequest" }
}

extension HotwordDetectionServiceFailure: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.HotwordDetectionServiceFailure" }
}

extension VisualQueryDetectionServiceFailure: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.VisualQueryDetectionServiceFailure" }
}

extension VisualQueryAttentionResult: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.VisualQueryAttentionResult" }
}

extension VisualQueryDetectedResult: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.VisualQueryDetectedResult" }
}

extension BiometricSourceType: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.BiometricSourceType" }
}

extension ContextHubMessage: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.ContextHubMessage" }
}

extension HubMessage: JavaParcelable {
    public static var javaClassName: String { "android.hardware.contexthub.HubMessage" }
}

extension NetworkKey: JavaParcelable {
    public static var javaClassName: String { "android.net.NetworkKey" }
}

extension NetworkScorerAppData: JavaParcelable {
    public static var javaClassName: String { "android.net.NetworkScorerAppData" }
}

extension DataShareRequest: JavaParcelable {
    public static var javaClassName: String { "android.view.contentcapture.DataShareRequest" }
}

extension DataRemovalRequest: JavaParcelable {
    public static var javaClassName: String { "android.view.contentcapture.DataRemovalRequest" }
}

extension InstantAppRequestInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.InstantAppRequestInfo" }
}

extension NotificationListenerFilter: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.NotificationListenerFilter" }
}

extension ObservingDevicePresenceRequest: JavaParcelable {
    public static var javaClassName: String { "android.companion.ObservingDevicePresenceRequest" }
}

extension InterfaceConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.net.InterfaceConfiguration" }
}

extension AdvertisingSetParameters: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.AdvertisingSetParameters" }
}

extension BluetoothLeScanSettings: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.ScanSettings" }
}

extension BluetoothActivityEnergyInfo: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothActivityEnergyInfo" }
}

extension BluetoothAvrcpPlayerSettings: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothAvrcpPlayerSettings" }
}

extension BluetoothLeAudioCodecConfig: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeAudioCodecConfig" }
}

extension BluetoothLeAudioCodecStatus: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeAudioCodecStatus" }
}

extension BluetoothLeBroadcastReceiveState: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeBroadcastReceiveState" }
}

extension BluetoothLeBroadcastSettings: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeBroadcastSettings" }
}

extension BluetoothLeCall: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothLeCall" }
}

extension CoexUnsafeChannel: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.CoexUnsafeChannel" }
}

extension WifiNetworkSelectionConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiNetworkSelectionConfig" }
}

extension AwarePairingConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.AwarePairingConfig" }
}

extension PublishConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.PublishConfig" }
}

extension SubscribeConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.SubscribeConfig" }
}

extension WifiAwareDataPathSecurityConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.WifiAwareDataPathSecurityConfig" }
}

extension LocaleConfig: JavaParcelable {
    public static var javaClassName: String { "android.app.LocaleConfig" }
}

extension AppTarget: JavaParcelable {
    public static var javaClassName: String { "android.app.prediction.AppTarget" }
}

extension AppTargetId: JavaParcelable {
    public static var javaClassName: String { "android.app.prediction.AppTargetId" }
}

extension AppTargetEvent: JavaParcelable {
    public static var javaClassName: String { "android.app.prediction.AppTargetEvent" }
}

extension ContentSelection: JavaParcelable {
    public static var javaClassName: String { "android.app.contentsuggestions.ContentSelection" }
}

extension ClassificationsRequest: JavaParcelable {
    public static var javaClassName: String { "android.app.contentsuggestions.ClassificationsRequest" }
}

extension ConversationChannel: JavaParcelable {
    public static var javaClassName: String { "android.app.people.ConversationChannel" }
}

extension ConversationStatus: JavaParcelable {
    public static var javaClassName: String { "android.app.people.ConversationStatus" }
}

extension ManualTimeSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.app.timedetector.ManualTimeSuggestion" }
}

extension CameraAttributes: JavaParcelable {
    public static var javaClassName: String { "android.app.wallpapereffectsgeneration.CameraAttributes" }
}

extension CinematicEffectRequest: JavaParcelable {
    public static var javaClassName: String { "android.app.wallpapereffectsgeneration.CinematicEffectRequest" }
}

extension CinematicEffectResponse: JavaParcelable {
    public static var javaClassName: String { "android.app.wallpapereffectsgeneration.CinematicEffectResponse" }
}

extension TexturedMesh: JavaParcelable {
    public static var javaClassName: String { "android.app.wallpapereffectsgeneration.TexturedMesh" }
}

extension PeriodicAdvertisingParameters: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.PeriodicAdvertisingParameters" }
}

extension ActivityPolicyExemption: JavaParcelable {
    public static var javaClassName: String { "android.companion.virtual.ActivityPolicyExemption" }
}

extension VirtualDevice: JavaParcelable {
    public static var javaClassName: String { "android.companion.virtual.VirtualDevice" }
}

extension SyncStatusInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.SyncStatusInfo" }
}

extension Credential: JavaParcelable {
    public static var javaClassName: String { "android.credentials.Credential" }
}

extension CredentialProviderInfo: JavaParcelable {
    public static var javaClassName: String { "android.credentials.CredentialProviderInfo" }
}

extension GetCredentialResponse: JavaParcelable {
    public static var javaClassName: String { "android.credentials.GetCredentialResponse" }
}

extension GeofenceHardwareRequestParcelable: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.GeofenceHardwareRequestParcelable" }
}

extension ProgramSelector: JavaParcelable {
    public static var javaClassName: String { "android.hardware.radio.ProgramSelector" }
}

extension RssiCurve: JavaParcelable {
    public static var javaClassName: String { "android.net.RssiCurve" }
}

extension ScoredNetwork: JavaParcelable {
    public static var javaClassName: String { "android.net.ScoredNetwork" }
}

extension Messenger: JavaParcelable {
    public static var javaClassName: String { "android.os.Messenger" }
}

extension ParcelableException: JavaParcelable {
    public static var javaClassName: String { "android.os.ParcelableException" }
}

extension WifiActivityEnergyInfo: JavaParcelable {
    public static var javaClassName: String { "android.os.connectivity.WifiActivityEnergyInfo" }
}

extension RecommendationInfo: JavaParcelable {
    public static var javaClassName: String { "android.printservice.recommendation.RecommendationInfo" }
}

extension Tile: JavaParcelable {
    public static var javaClassName: String { "android.service.quicksettings.Tile" }
}

extension SpellCheckerInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.textservice.SpellCheckerInfo" }
}

extension SpellCheckerSubtype: JavaParcelable {
    public static var javaClassName: String { "android.view.textservice.SpellCheckerSubtype" }
}

extension InstanceId: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.logging.InstanceId" }
}

extension IpPrefix: JavaParcelable {
    public static var javaClassName: String { "android.net.IpPrefix" }
}

extension RouteInfo: JavaParcelable {
    public static var javaClassName: String { "android.net.RouteInfo" }
}

extension NetworkTemplate: JavaParcelable {
    public static var javaClassName: String { "android.net.NetworkTemplate" }
}

extension NetworkPolicy: JavaParcelable {
    public static var javaClassName: String { "android.net.NetworkPolicy" }
}

extension VpnConfig: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.net.VpnConfig" }
}

extension VpnProfile: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.net.VpnProfile" }
}

extension SearchableInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.SearchableInfo" }
}

extension AppWidgetProviderInfo: JavaParcelable {
    public static var javaClassName: String { "android.appwidget.AppWidgetProviderInfo" }
}

extension SoundTrigger.ConfidenceLevel: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$ConfidenceLevel" }
}

extension SoundTrigger.Keyphrase: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$Keyphrase" }
}

extension SoundTrigger.RecognitionEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$RecognitionEvent" }
}

extension SoundTrigger.KeyphraseRecognitionEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$KeyphraseRecognitionEvent" }
}

extension SoundTrigger.GenericRecognitionEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$GenericRecognitionEvent" }
}

extension SoundTrigger.KeyphraseRecognitionExtra: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$KeyphraseRecognitionExtra" }
}

extension SoundTrigger.KeyphraseSoundModel: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$KeyphraseSoundModel" }
}

extension SoundTrigger.ModelParamRange: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$ModelParamRange" }
}

extension SoundTrigger.ModuleProperties: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$ModuleProperties" }
}

extension SoundTrigger.RecognitionConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.soundtrigger.SoundTrigger$RecognitionConfig" }
}

extension AudioFormat: JavaParcelable {
    public static var javaClassName: String { "android.media.AudioFormat" }
}

extension AudioTimestamp: JavaParcelable {
    public static var javaClassName: String { "android.media.AudioTimestamp" }
}

extension MediaSyncEvent: JavaParcelable {
    public static var javaClassName: String { "android.media.MediaSyncEvent" }
}

extension HotwordAudioStream: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.HotwordAudioStream" }
}

extension HotwordDetectedResult: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.HotwordDetectedResult" }
}

extension SoundTriggerFailure: JavaParcelable {
    public static var javaClassName: String { "android.service.voice.SoundTriggerFailure" }
}

extension UceLong: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.common.UceLong" }
}

extension StatusCode: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.common.StatusCode" }
}

extension CapInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.common.CapInfo" }
}

extension OptionsCapInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.options.OptionsCapInfo" }
}

extension OptionsCmdId: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.options.OptionsCmdId" }
}

extension OptionsCmdStatus: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.options.OptionsCmdStatus" }
}

extension OptionsSipResponse: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.options.OptionsSipResponse" }
}

extension PresCapInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresCapInfo" }
}

extension PresCmdId: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresCmdId" }
}

extension PresCmdStatus: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresCmdStatus" }
}

extension PresPublishTriggerType: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresPublishTriggerType" }
}

extension PresResInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresResInfo" }
}

extension PresResInstanceInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresResInstanceInfo" }
}

extension PresRlmiInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresRlmiInfo" }
}

extension PresServiceInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresServiceInfo" }
}

extension PresSipResponse: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresSipResponse" }
}

extension PresSubscriptionState: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresSubscriptionState" }
}

extension PresTupleInfo: JavaParcelable {
    public static var javaClassName: String { "com.android.ims.internal.uce.presence.PresTupleInfo" }
}

extension HealthStatsParceler: JavaParcelable {
    public static var javaClassName: String { "android.os.health.HealthStatsParceler" }
}

extension TimerStat: JavaParcelable {
    public static var javaClassName: String { "android.os.health.TimerStat" }
}

extension DropBoxManager.Entry: JavaParcelable {
    public static var javaClassName: String { "android.os.DropBoxManager$Entry" }
}

extension PackageInstaller.InstallConstraints: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageInstaller$InstallConstraints" }
}

extension WifiScanner.ScanData: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiScanner$ScanData" }
}

extension RangingResult: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.rtt.RangingResult" }
}

extension ResponderLocation: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.rtt.ResponderLocation" }
}

extension CivicLocation: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.rtt.CivicLocation" }
}

extension SigningDetails: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.SigningDetails" }
}

extension AssociationRequest: JavaParcelable {
    public static var javaClassName: String { "android.companion.AssociationRequest" }
}

extension BluetoothDeviceFilter: JavaParcelable {
    public static var javaClassName: String { "android.companion.BluetoothDeviceFilter" }
}

extension BluetoothLeDeviceFilter: JavaParcelable {
    public static var javaClassName: String { "android.companion.BluetoothLeDeviceFilter" }
}

extension WifiDeviceFilter: JavaParcelable {
    public static var javaClassName: String { "android.companion.WifiDeviceFilter" }
}

extension PromptInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.PromptInfo" }
}

extension BluetoothLeScanFilter: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.ScanFilter" }
}

extension TransportBlockFilter: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.TransportBlockFilter" }
}

extension InputMethodInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InputMethodInfo" }
}

extension InputMethodInfoSafeList: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.inputmethod.InputMethodInfoSafeList" }
}

extension Notification: JavaParcelable {
    public static var javaClassName: String { "android.app.Notification" }
}

extension Notification.Action: JavaParcelable {
    public static var javaClassName: String { "android.app.Notification$Action" }
}

extension RemoteInput: JavaParcelable {
    public static var javaClassName: String { "android.app.RemoteInput" }
}

extension StatusBarNotification: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.StatusBarNotification" }
}

extension SnoozeCriterion: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.SnoozeCriterion" }
}

extension NotificationRankingUpdate: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.NotificationRankingUpdate" }
}

extension NotificationStats: JavaParcelable {
    public static var javaClassName: String { "android.service.notification.NotificationStats" }
}

extension RemoteViews: JavaParcelable {
    public static var javaClassName: String { "android.widget.RemoteViews" }
}

extension RemoteViews.RemoteCollectionItems: JavaParcelable {
    public static var javaClassName: String { "android.widget.RemoteViews$RemoteCollectionItems" }
}

extension WindowManager.LayoutParams: JavaParcelable {
    public static var javaClassName: String { "android.view.WindowManager$LayoutParams" }
}

extension Surface: JavaParcelable {
    public static var javaClassName: String { "android.view.Surface" }
}

extension SurfaceControl: JavaParcelable {
    public static var javaClassName: String { "android.view.SurfaceControl" }
}

extension SurfaceControlViewHost.SurfacePackage: JavaParcelable {
    public static var javaClassName: String { "android.view.SurfaceControlViewHost$SurfacePackage" }
}

extension DisplayAreaInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.DisplayAreaInfo" }
}

extension InsetsState: JavaParcelable {
    public static var javaClassName: String { "android.view.InsetsState" }
}

extension InsetsSource: JavaParcelable {
    public static var javaClassName: String { "android.view.InsetsSource" }
}

extension InsetsSourceControl: JavaParcelable {
    public static var javaClassName: String { "android.view.InsetsSourceControl" }
}

extension InsetsSourceControl.Array: JavaParcelable {
    public static var javaClassName: String { "android.view.InsetsSourceControl$Array" }
}

extension DisplayShape: JavaParcelable {
    public static var javaClassName: String { "android.view.DisplayShape" }
}

extension RoundedCorners: JavaParcelable {
    public static var javaClassName: String { "android.view.RoundedCorners" }
}

extension InputTransferToken: JavaParcelable {
    public static var javaClassName: String { "android.window.InputTransferToken" }
}

extension InputChannel: JavaParcelable {
    public static var javaClassName: String { "android.view.InputChannel" }
}

extension InputEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.InputEvent" }
}

extension MotionEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.MotionEvent" }
}

extension VerifiedInputEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.VerifiedInputEvent" }
}

extension InputMonitor: JavaParcelable {
    public static var javaClassName: String { "android.view.InputMonitor" }
}

extension InputBindResult: JavaParcelable {
    public static var javaClassName: String { "com.android.internal.inputmethod.InputBindResult" }
}

extension CombinedVibration: JavaParcelable {
    public static var javaClassName: String { "android.os.CombinedVibration" }
}

extension EditorInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.EditorInfo" }
}

extension SurroundingText: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.SurroundingText" }
}

extension TransitionInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.TransitionInfo" }
}

extension SurfaceControl.Transaction: JavaParcelable {
    public static var javaClassName: String { "android.view.SurfaceControl$Transaction" }
}

extension WallpaperDescription: JavaParcelable {
    public static var javaClassName: String { "android.app.wallpaper.WallpaperDescription" }
}

extension VirtualCameraConfig: JavaParcelable {
    public static var javaClassName: String { "android.companion.virtual.camera.VirtualCameraConfig" }
}

extension VirtualSensor: JavaParcelable {
    public static var javaClassName: String { "android.companion.virtual.sensor.VirtualSensor" }
}

extension VirtualSensorEvent: JavaParcelable {
    public static var javaClassName: String { "android.companion.virtual.sensor.VirtualSensorEvent" }
}

extension VibrationAttributes: JavaParcelable {
    public static var javaClassName: String { "android.os.VibrationAttributes" }
}

extension RemoteAnimationTarget: JavaParcelable {
    public static var javaClassName: String { "android.view.RemoteAnimationTarget" }
}

extension RemoteAnimationDefinition: JavaParcelable {
    public static var javaClassName: String { "android.view.RemoteAnimationDefinition" }
}

extension RemoteAnimationAdapter: JavaParcelable {
    public static var javaClassName: String { "android.view.RemoteAnimationAdapter" }
}

extension PointF: JavaParcelable {
    public static var javaClassName: String { "android.graphics.PointF" }
}

extension AccessibilityNodeInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.accessibility.AccessibilityNodeInfo" }
}

extension SmartspaceTargetEvent: JavaParcelable {
    public static var javaClassName: String { "android.app.smartspace.SmartspaceTargetEvent" }
}

extension SmartspaceTarget: JavaParcelable {
    public static var javaClassName: String { "android.app.smartspace.SmartspaceTarget" }
}

extension PackageInstaller.SessionParams: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageInstaller$SessionParams" }
}

extension SoftApInfo: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.SoftApInfo" }
}

extension DragEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.DragEvent" }
}

extension InlineSuggestionsRequest: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InlineSuggestionsRequest" }
}

extension ParcelableHandwritingGesture: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.ParcelableHandwritingGesture" }
}

extension TranslationContext: JavaParcelable {
    public static var javaClassName: String { "android.view.translation.TranslationContext" }
}

extension BackMotionEvent: JavaParcelable {
    public static var javaClassName: String { "android.window.BackMotionEvent" }
}

extension ImeOnBackInvokedDispatcher: JavaParcelable {
    public static var javaClassName: String { "android.window.ImeOnBackInvokedDispatcher" }
}

extension WifiClient: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiClient" }
}

extension HostUsiVersion: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.HostUsiVersion" }
}

extension InputSensorInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.InputSensorInfo" }
}

extension KeyGlyphMap: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.KeyGlyphMap" }
}

extension KeyboardLayoutSelectionResult: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.KeyboardLayoutSelectionResult" }
}

extension VirtualDpadConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualDpadConfig" }
}

extension VirtualKeyboardConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualKeyboardConfig" }
}

extension VirtualMouseButtonEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualMouseButtonEvent" }
}

extension VirtualMouseConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualMouseConfig" }
}

extension VirtualMouseRelativeEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualMouseRelativeEvent" }
}

extension VirtualMouseScrollEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualMouseScrollEvent" }
}

extension VirtualNavigationTouchpadConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualNavigationTouchpadConfig" }
}

extension VirtualRotaryEncoderConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualRotaryEncoderConfig" }
}

extension VirtualRotaryEncoderScrollEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualRotaryEncoderScrollEvent" }
}

extension VirtualStylusButtonEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualStylusButtonEvent" }
}

extension VirtualStylusConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualStylusConfig" }
}

extension VirtualStylusMotionEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualStylusMotionEvent" }
}

extension VirtualTouchEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualTouchEvent" }
}

extension VirtualTouchscreenConfig: JavaParcelable {
    public static var javaClassName: String { "android.hardware.input.VirtualTouchscreenConfig" }
}

extension ApkChecksum: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ApkChecksum" }
}

extension ChangedPackages: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.ChangedPackages" }
}

extension Checksum: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.Checksum" }
}

extension InstallSourceInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.InstallSourceInfo" }
}

extension LauncherUserInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.LauncherUserInfo" }
}

extension PackageStats: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageStats" }
}

extension PermissionGroupInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PermissionGroupInfo" }
}

extension SharedLibraryInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.SharedLibraryInfo" }
}

extension SuspendDialogInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.SuspendDialogInfo" }
}

extension UserProperties: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.UserProperties" }
}

extension VerifierDeviceIdentity: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.VerifierDeviceIdentity" }
}

extension PackageInstaller.PreapprovalDetails: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageInstaller$PreapprovalDetails" }
}

extension PackageInstaller.SessionInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageInstaller$SessionInfo" }
}

extension PackageManager.ComponentEnabledSetting: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageManager$ComponentEnabledSetting" }
}

extension PackageManager.Property: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageManager$Property" }
}

extension DomainOwner: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.verify.domain.DomainOwner" }
}

extension DomainVerificationInfo: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.verify.domain.DomainVerificationInfo" }
}

extension DomainVerificationUserState: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.verify.domain.DomainVerificationUserState" }
}

extension PackageInfoLite: JavaParcelable {
    public static var javaClassName: String { "android.content.pm.PackageInfoLite" }
}

extension PatternMatcher: JavaParcelable {
    public static var javaClassName: String { "android.os.PatternMatcher" }
}

extension BlockingOption: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.BlockingOption" }
}

extension MscsParams: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.MscsParams" }
}

extension SoftApCapability: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.SoftApCapability" }
}

extension WifiAvailableChannel: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiAvailableChannel" }
}

extension WifiConnectedSessionInfo: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiConnectedSessionInfo" }
}

extension WifiNetworkSpecifier: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiNetworkSpecifier" }
}

extension WifiNetworkSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiNetworkSuggestion" }
}

extension WifiUsabilityStatsEntry: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiUsabilityStatsEntry" }
}

extension WifiScanner.PnoSettings: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiScanner$PnoSettings" }
}

extension WifiManager.AddNetworkResult: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiManager$AddNetworkResult" }
}

extension AwareParams: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.AwareParams" }
}

extension AwareResources: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.AwareResources" }
}

extension WifiP2pDeviceList: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.p2p.WifiP2pDeviceList" }
}

extension WifiP2pGroupList: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.p2p.WifiP2pGroupList" }
}

extension WifiAwareCharacteristics: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.Characteristics" }
}

extension WifiAwareConfigRequest: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.aware.ConfigRequest" }
}

extension WifiUsdCharacteristics: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.usd.Characteristics" }
}

extension WifiUsdPublishConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.usd.PublishConfig" }
}

extension WifiUsdSubscribeConfig: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.usd.SubscribeConfig" }
}

extension TwtRequest: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.twt.TwtRequest" }
}

extension OsuProvider: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.hotspot2.OsuProvider" }
}

extension PasspointConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.hotspot2.PasspointConfiguration" }
}

extension SoftApState: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.SoftApState" }
}

extension WifiInfo: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.WifiInfo" }
}

extension RangingRequest: JavaParcelable {
    public static var javaClassName: String { "android.net.wifi.rtt.RangingRequest" }
}

extension ClientWindowFrames: JavaParcelable {
    public static var javaClassName: String { "android.window.ClientWindowFrames" }
}

extension DisplayAreaAppearedInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.DisplayAreaAppearedInfo" }
}

extension OnBackInvokedCallbackInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.OnBackInvokedCallbackInfo" }
}

extension RemoteTransition: JavaParcelable {
    public static var javaClassName: String { "android.window.RemoteTransition" }
}

extension ScreenCapture.ScreenCaptureListener: JavaParcelable {
    public static var javaClassName: String { "android.window.ScreenCapture$ScreenCaptureListener" }
}

extension SizeConfigurationBuckets: JavaParcelable {
    public static var javaClassName: String { "android.window.SizeConfigurationBuckets" }
}

extension StartingWindowInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.StartingWindowInfo" }
}

extension StartingWindowRemovalInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.StartingWindowRemovalInfo" }
}

extension TaskFragmentTransaction: JavaParcelable {
    public static var javaClassName: String { "android.window.TaskFragmentTransaction" }
}

extension TransitionRequestInfo: JavaParcelable {
    public static var javaClassName: String { "android.window.TransitionRequestInfo" }
}

extension BluetoothAudioConfig: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothAudioConfig" }
}

extension BluetoothCodecConfig: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothCodecConfig" }
}

extension BluetoothCodecStatus: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothCodecStatus" }
}

extension BluetoothCodecType: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothCodecType" }
}

extension BluetoothHearingAid.AdvertisementServiceData: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothHearingAid$AdvertisementServiceData" }
}

extension BluetoothHidDeviceAppSdpSettings: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothHidDeviceAppSdpSettings" }
}

extension BluetoothQualityReport: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothQualityReport" }
}

extension BufferConstraint: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BufferConstraint" }
}

extension BufferConstraints: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BufferConstraints" }
}

extension OobData: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.OobData" }
}

extension ChannelSoundingParams: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.ChannelSoundingParams" }
}

extension DistanceMeasurementMethod: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.DistanceMeasurementMethod" }
}

extension DistanceMeasurementParams: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.DistanceMeasurementParams" }
}

extension DistanceMeasurementResult: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.DistanceMeasurementResult" }
}

extension PeriodicAdvertisingReport: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.le.PeriodicAdvertisingReport" }
}

extension BluetoothHidDeviceAppQosSettings: JavaParcelable {
    public static var javaClassName: String { "android.bluetooth.BluetoothHidDeviceAppQosSettings" }
}

extension BatteryProperty: JavaParcelable {
    public static var javaClassName: String { "android.os.BatteryProperty" }
}

extension BluetoothBatteryStats: JavaParcelable {
    public static var javaClassName: String { "android.os.BluetoothBatteryStats" }
}

extension CpuUsageInfo: JavaParcelable {
    public static var javaClassName: String { "android.os.CpuUsageInfo" }
}

extension ExternalVibration: JavaParcelable {
    public static var javaClassName: String { "android.os.ExternalVibration" }
}

extension Message: JavaParcelable {
    public static var javaClassName: String { "android.os.Message" }
}

extension PowerSaveState: JavaParcelable {
    public static var javaClassName: String { "android.os.PowerSaveState" }
}

extension UserManager.EnforcingUser: JavaParcelable {
    public static var javaClassName: String { "android.os.UserManager$EnforcingUser" }
}

extension VibratorInfo: JavaParcelable {
    public static var javaClassName: String { "android.os.VibratorInfo" }
}

extension WakeLockStats: JavaParcelable {
    public static var javaClassName: String { "android.os.WakeLockStats" }
}

extension CellularBatteryStats: JavaParcelable {
    public static var javaClassName: String { "android.os.connectivity.CellularBatteryStats" }
}

extension GpsBatteryStats: JavaParcelable {
    public static var javaClassName: String { "android.os.connectivity.GpsBatteryStats" }
}

extension WifiBatteryStats: JavaParcelable {
    public static var javaClassName: String { "android.os.connectivity.WifiBatteryStats" }
}

extension StorageVolume: JavaParcelable {
    public static var javaClassName: String { "android.os.storage.StorageVolume" }
}

extension VolumeInfo: JavaParcelable {
    public static var javaClassName: String { "android.os.storage.VolumeInfo" }
}

extension VolumeRecord: JavaParcelable {
    public static var javaClassName: String { "android.os.storage.VolumeRecord" }
}

extension ActivityChangedEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.ActivityChangedEvent" }
}

extension GeofenceHardwareMonitorEvent: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.GeofenceHardwareMonitorEvent" }
}

extension HubInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.HubInfo" }
}

extension NanoApp: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.NanoApp" }
}

extension NanoAppBinary: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.NanoAppBinary" }
}

extension NanoAppFilter: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.NanoAppFilter" }
}

extension NanoAppInstanceInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.NanoAppInstanceInfo" }
}

extension NanoAppState: JavaParcelable {
    public static var javaClassName: String { "android.hardware.location.NanoAppState" }
}

extension Location: JavaParcelable {
    public static var javaClassName: String { "android.location.Location" }
}

extension ConversationActions.Request: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.ConversationActions$Request" }
}

extension SelectionEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.SelectionEvent" }
}

extension TextClassification.Request: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextClassification$Request" }
}

extension TextClassificationContext: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextClassificationContext" }
}

/// Java writes the subclass, such as `TextClassifierEvent$TextSelectionEvent`;
/// the creator of `TextClassifierEvent` reads any of them.
extension TextClassifierEvent: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextClassifierEvent" }
}

extension TextLanguage.Request: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextLanguage$Request" }
}

extension TextLinks.Request: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextLinks$Request" }
}

extension TextSelection.Request: JavaParcelable {
    public static var javaClassName: String { "android.view.textclassifier.TextSelection$Request" }
}

extension AuthenticationAcquiredInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationAcquiredInfo" }
}

extension AuthenticationErrorInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationErrorInfo" }
}

extension AuthenticationFailedInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationFailedInfo" }
}

extension AuthenticationHelpInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationHelpInfo" }
}

extension AuthenticationStartedInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationStartedInfo" }
}

extension AuthenticationStoppedInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationStoppedInfo" }
}

extension AuthenticationSucceededInfo: JavaParcelable {
    public static var javaClassName: String { "android.hardware.biometrics.events.AuthenticationSucceededInfo" }
}

extension ExternalTimeSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.app.time.ExternalTimeSuggestion" }
}

extension LocationTimeZoneAlgorithmStatus: JavaParcelable {
    public static var javaClassName: String { "android.app.time.LocationTimeZoneAlgorithmStatus" }
}

extension TelephonyTimeZoneAlgorithmStatus: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TelephonyTimeZoneAlgorithmStatus" }
}

extension TimeCapabilities: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeCapabilities" }
}

extension TimeCapabilitiesAndConfig: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeCapabilitiesAndConfig" }
}

extension TimeConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeConfiguration" }
}

extension TimeState: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeState" }
}

extension TimeZoneCapabilities: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeZoneCapabilities" }
}

extension TimeZoneCapabilitiesAndConfig: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeZoneCapabilitiesAndConfig" }
}

extension TimeZoneConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeZoneConfiguration" }
}

extension TimeZoneDetectorStatus: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeZoneDetectorStatus" }
}

extension TimeZoneState: JavaParcelable {
    public static var javaClassName: String { "android.app.time.TimeZoneState" }
}

extension TelephonyTimeSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.app.timedetector.TelephonyTimeSuggestion" }
}

extension TelephonyTimeZoneSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.app.timezonedetector.TelephonyTimeZoneSuggestion" }
}

extension TimeZoneProviderStatus: JavaParcelable {
    public static var javaClassName: String { "android.service.timezone.TimeZoneProviderStatus" }
}

extension Slice: JavaParcelable {
    public static var javaClassName: String { "android.app.slice.Slice" }
}

extension ClearCredentialStateRequest: JavaParcelable {
    public static var javaClassName: String { "android.credentials.ClearCredentialStateRequest" }
}

extension CreateCredentialRequest: JavaParcelable {
    public static var javaClassName: String { "android.credentials.CreateCredentialRequest" }
}

extension CreateCredentialResponse: JavaParcelable {
    public static var javaClassName: String { "android.credentials.CreateCredentialResponse" }
}

extension CredentialDescription: JavaParcelable {
    public static var javaClassName: String { "android.credentials.CredentialDescription" }
}

extension PrepareGetCredentialResponseInternal: JavaParcelable {
    public static var javaClassName: String { "android.credentials.PrepareGetCredentialResponseInternal" }
}

extension RegisterCredentialDescriptionRequest: JavaParcelable {
    public static var javaClassName: String { "android.credentials.RegisterCredentialDescriptionRequest" }
}

extension UnregisterCredentialDescriptionRequest: JavaParcelable {
    public static var javaClassName: String { "android.credentials.UnregisterCredentialDescriptionRequest" }
}

extension GetCandidateCredentialsResponse: JavaParcelable {
    public static var javaClassName: String { "android.credentials.GetCandidateCredentialsResponse" }
}

extension ApplicationStartInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.ApplicationStartInfo" }
}

extension AsyncNotedAppOp: JavaParcelable {
    public static var javaClassName: String { "android.app.AsyncNotedAppOp" }
}

extension GameModeConfiguration: JavaParcelable {
    public static var javaClassName: String { "android.app.GameModeConfiguration" }
}

extension GameModeInfo: JavaParcelable {
    public static var javaClassName: String { "android.app.GameModeInfo" }
}

extension NotificationHistory: JavaParcelable {
    public static var javaClassName: String { "android.app.NotificationHistory" }
}

extension RemoteLockscreenValidationSession: JavaParcelable {
    public static var javaClassName: String { "android.app.RemoteLockscreenValidationSession" }
}

extension Vr2dDisplayProperties: JavaParcelable {
    public static var javaClassName: String { "android.app.Vr2dDisplayProperties" }
}

extension BeginCreateCredentialRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.BeginCreateCredentialRequest" }
}

extension BeginCreateCredentialResponse: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.BeginCreateCredentialResponse" }
}

extension BeginGetCredentialRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.BeginGetCredentialRequest" }
}

extension BeginGetCredentialResponse: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.BeginGetCredentialResponse" }
}

extension CredentialProviderClearCredentialStateRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.ClearCredentialStateRequest" }
}

extension CreateEntry: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.CreateEntry" }
}

extension CredentialEntry: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.CredentialEntry" }
}

extension CredentialProviderAction: JavaParcelable {
    public static var javaClassName: String { "android.service.credentials.Action" }
}

extension CorrectionInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.CorrectionInfo" }
}

extension ExtractedText: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.ExtractedText" }
}

extension ExtractedTextRequest: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.ExtractedTextRequest" }
}

extension InlineSuggestion: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InlineSuggestion" }
}

extension InlineSuggestionInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InlineSuggestionInfo" }
}

extension InlineSuggestionsResponse: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InlineSuggestionsResponse" }
}

extension InputBinding: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InputBinding" }
}

extension InputContentInfo: JavaParcelable {
    public static var javaClassName: String { "android.view.inputmethod.InputContentInfo" }
}

extension GetValueRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.GetValueRequest" }
}

extension MetadataRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.MetadataRequest" }
}

extension MetadataResult: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.MetadataResult" }
}

extension SetValueRequest: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.SetValueRequest" }
}

extension SetValueResult: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.SetValueResult" }
}

extension GetValueResult: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.GetValueResult" }
}

extension SettingsPreferenceMetadata: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.SettingsPreferenceMetadata" }
}

extension SettingsPreferenceValue: JavaParcelable {
    public static var javaClassName: String { "android.service.settings.preferences.SettingsPreferenceValue" }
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

// MARK: - Class-named parcelables

extension Parcel {

    /// `writeParcelable`: the Java class name as a `String16`, then the
    /// fields; a null string for none.
    mutating func appendParcelable(_ value: (some JavaParcelable)?) throws {
        guard let value else {
            appendNullString()
            return
        }
        append(type(of: value).javaClassName)
        try value.write(to: &self)
    }

    /// `writeParcelableArray`: a count (`-1` for null), then each element
    /// behind its Java class name.
    mutating func appendParcelableArray<Element: JavaParcelable>(_ values: [Element]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { try appendParcelable(value) }
    }

    /// `writeList` of parcelables: a count (`-1` for null), then each
    /// element as `writeValue` writes it for ``AndroidRelease/current``: a
    /// `VAL_PARCELABLE`, then, from Android 13, the length of the rest, then
    /// the Java class name and the element.
    mutating func appendParcelableList<Element: JavaParcelable>(_ values: [Element]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { try appendParcelableValue(value) }
    }

    /// `writeValue` of a parcelable for ``AndroidRelease/current``: a
    /// `VAL_PARCELABLE`, then, from Android 13, the length of the rest, then
    /// the Java class name and the value. A null value is a `VAL_NULL`.
    ///
    /// The value is written in place, so binders in it are kept.
    mutating func appendParcelableValue<Element: JavaParcelable>(_ value: Element?) throws {
        guard let value else {
            append(Bundle.Value.nullType)
            return
        }
        append(Bundle.Value.parcelableType)
        if AndroidRelease.current >= .android13 {
            var measured = Parcel()
            try measured.appendParcelable(value)
            append(Int32(measured.count))
        }
        try appendParcelable(value)
    }

    /// A `String16`, or a null string for `nil`.
    mutating func appendOptionalString(_ string: String?) {
        if let string { append(string) } else { appendNullString() }
    }
}

extension Parcel.Reader {

    /// `readParcelable` for one class: `nil` for a null class name, and an
    /// error for another class, whose fields cannot be skipped.
    mutating func readParcelable<Element: JavaParcelable>(_ type: Element.Type) throws -> Element? {
        guard let name = try readString() else { return nil }
        guard name == Element.javaClassName else { throw ParcelableClassError(expected: Element.javaClassName, actual: name) }
        return try Element(from: &self)
    }

    /// `readParcelableArray` for one class. Null elements, which Java allows,
    /// are dropped.
    mutating func readParcelableArray<Element: JavaParcelable>(_ type: Element.Type) throws -> [Element]? {
        try readArray { try $0.readParcelable(Element.self) }?.compactMap { $0 }
    }

    /// `readList` of parcelables of one class, as ``Parcel/appendParcelableList(_:)``
    /// writes it. Null elements are dropped, and any other value throws.
    mutating func readParcelableList<Element: JavaParcelable>(_ type: Element.Type) throws -> [Element]? {
        try readArray { try $0.readParcelableValue(Element.self) }?.compactMap { $0 }
    }

    /// `readValue` of a parcelable of one class, as
    /// ``Parcel/appendParcelableValue(_:)`` writes it. Any other value but
    /// null throws.
    mutating func readParcelableValue<Element: JavaParcelable>(_ type: Element.Type) throws -> Element? {
        let valueType = try readInt32()
        if valueType == Bundle.Value.nullType { return nil }
        guard valueType == Bundle.Value.parcelableType else {
            throw ParcelableClassError(expected: Element.javaClassName, actual: "VAL \(valueType)")
        }
        guard AndroidRelease.current >= .android13 else { return try readParcelable(Element.self) }
        let length = try readInt32()
        guard length >= 0, Int(length) <= remaining else { throw ParcelError.invalidLength(length) }
        let end = offset + Int(length)
        let element = try readParcelable(Element.self)
        guard offset <= end else { throw ParcelError.invalidLength(length) }
        _ = try read(count: end - offset)
        return element
    }
}

/// A parcelable of another Java class than expected was read.
public struct ParcelableClassError: Error, Equatable, Sendable {
    public var expected: String
    public var actual: String
}

// MARK: - Parcelable values

public extension Bundle.Value {

    /// `VAL_PARCELABLE`.
    internal static let parcelableType: Int32 = 4

    /// `VAL_MAP`.
    internal static let mapType: Int32 = 2

    /// `VAL_LIST`.
    internal static let listType: Int32 = 11

    /// `VAL_NULL`.
    internal static let nullType: Int32 = -1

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
