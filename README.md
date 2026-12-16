# swift-aidl

A Swift package for parsing AIDL and generating Swift Binder bindings.

The package currently provides an initial lexer and parser alongside scaffolding:

- `AIDLCore`: the parser, type resolver, and initial integer expression evaluator.
- `aidl-swift`: a command-line frontend with `parse`, `check`, and `generate` commands.
- `AIDLPlugin`: a SwiftPM build tool plugin for generating bindings.

Run `aidl-swift check -I <include-directory> <source.aidl>` to parse a source
and its imports, resolve type references, and evaluate scalar `byte`, `int`,
and `long` constants and enum values. Evaluated values are available as
`AIDLSourceGraph.integerConstants` through `AIDLCore`.

For code generation preflight, pass `manualParcelables` to
`AIDLCompiler.analyze` as a set of fully qualified names. References to opaque
parcelables then require either a structured declaration in the include roots
or a registered manual implementation.

## Swift bindings

```sh
swift run aidl-swift generate -o IEcho.swift IEcho.aidl
```

The generator emits a Swift protocol, proxy, stub, and transaction codes for
each interface. It exposes evaluated integer and `String` interface constants
as static Swift properties. String constant expressions support AIDL literals,
concatenation, and references to constants in the same interface.
It supports scalar input parameters and return values
(`byte`, `int`, `long`, `boolean`, `char`, `float`, and `double`), `void`
methods, and one-way calls. Interface methods also support `String` and
`@nullable String` inputs and results using Binder's UTF-16 string encoding.
The generator preserves method order with Java source annotations such as
`@JavaPassthrough` and `@UnsupportedAppUsage`. Strings marked `@utf8InCpp`
still use UTF-16 on the wire.
Interfaces and methods can carry `@EnforcePermission`, `@RequiresNoPermission`,
and `@PermissionManuallyEnforced`. These don't change the wire format, and
generated stubs don't check permissions: a service implementation must check
the caller itself, using `BinderCaller.current`.
`byte[]` and `@nullable byte[]` map to `[UInt8]` and `[UInt8]?`.
Interface methods support arrays of all primitive types listed above,
including nullable arrays.
Two-way methods support non-nullable primitive, string, enum, and parcelable
arrays as `inout` parameters.
Their lengths stay fixed for the call, and the caller receives updates after
the reply has been decoded.
Non-nullable `inout List<String>` and typed-object lists can also change length.
Two-way methods can declare these lists as `out`. The Swift stub receives
empty lists, and the proxy replaces the caller's lists from the reply.
Non-nullable primitive and enum arrays can be `out` too. The proxy sends only
the length of the caller's array, so pass one as long as the result should be.
The stub receives an array of zeros, of at most 1,000,000 elements as in Java.
Two-way methods can also have `out` and `inout` parcelables and unions. An
`out` one is always an optional `inout` parameter in Swift: the stub receives
`nil`, and the caller's value becomes what the service set, or `nil` if it set
nothing.
`String[]` and `List<String>` map to `[String]`. Their `@nullable` forms
map to `[String?]?` and preserve null elements.
Arrays and lists of generated parcelables and unions use Binder typed-object
encoding. Their nullable forms also preserve null collections and elements.
`Map<String, String>` and string-keyed maps of generated parcelables or
unions map to Swift dictionaries in methods, parcelable fields, and union variants.
The `@nullable` form allows a null map. Keys and values must be non-null.
Java writes every generic map's keys as strings, so other key types are not
supported. An untyped `Map` or `List` in a method generates
`AndroidFramework.Map` or `AndroidFramework.List`: their entries are typed
values, as in a `Bundle`, so they need framework parcelables.
The generator emits `BinderParcelable` structs for
structured parcelables with scalar, string, and primitive-array fields. It supports
explicit defaults for integer and string expressions without named references,
and for boolean literals. Missing trailing fields use the same defaults as the
generated initializer. For a method
that takes or returns a parcelable, generate the interface and the parcelable
separately, passing the import root with `-I`. Use `@nullable` on a parcelable
input or result to generate an optional Swift value. Compile both outputs in a target
that depends on `Binder` 0.2.2.

Structured parcelables and unions can contain generated parcelables and unions.
Nullable parcelable fields default to `nil` and required fields default to an
initialized value. A union's initializer selects its first variant. Generate
each referenced type separately. Recursive typed-object fields are unsupported.
Parcelables and unions also support string collections, enum arrays, and typed-object
collections as fields or variants, with the same encoding as interface methods.

Parcelables, unions and enums declared inside a parcelable or union are
generated with it, as Swift types nested in its type, and are referred to by
their path, such as `AidlInputGestureData.Trigger`. A nested interface is not
supported, nor is a field whose top-level type a nested type of the same name
would hide.

For an opaque parcelable used by an interface method, supply a Swift
type with the same unqualified name that conforms to `BinderParcelable`. One
declared as a nested Java class, such as `parcelable ImeTracker.Token;`, is
the nested Swift type of the same path.
Register its fully qualified AIDL name with `--manual-parcelable` or the
plugin's `manualParcelables` array. The binding writes the presence marker,
and the manual type handles the payload layout. Methods can use the registered
type directly or in arrays and lists, including nullable collections and elements,
or as the values of a string-keyed map.

Fields of structured parcelables and union variants can use registered types
too. Such a field is always optional in Swift and starts as `nil`, as it starts
as null in Java. `ParceledListSlice` is not supported as a field.

The `AndroidFramework` library implements common Android framework
parcelables whose layout AOSP defines only in Java. Each one writes what its
Java `writeToParcel` writes.

Several of them, including `Intent` and the package manager types, have no
length prefix and gained fields in most Android releases, so both sides must
use the same release's layout. Set `AndroidRelease.current` to the device's
release before the first transaction, for example
`AndroidRelease.current = AndroidRelease(apiLevel: 34)!`. Android 11 through
16 are supported, and the default is Android 16. Android 12L (API 32) is
a release of its own, since it changed several layouts.

- `AccessibilityNodeInfo`, `Account`, `ActivityChangedEvent` (with
  `ActivityRecognitionEvent`), `ActivityPolicyExemption`, `Adjustment`,
  `AdvertiseData` (with `TransportDiscoveryData` and `TransportBlock`),
  `AdvertisingSetParameters`, `AmbientContextEventRequest`, `ApkChecksum`,
  `ApplicationStartInfo`, `AppPredictionContext`, `AppPredictionSessionId`,
  `AppTarget`, `AppTargetEvent`, `AppTargetId`, `AppWidgetProviderInfo`,
  `AssociationInfo` (with `AssociatedDevice` and `DeviceId`),
  `AssociationRequest`, `AsyncNotedAppOp`, `AttributionSource`, `AudioFormat`,
  `AudioTimestamp`, `AuthenticationAcquiredInfo`, `AuthenticationErrorInfo`,
  `AuthenticationFailedInfo`, `AuthenticationHelpInfo`,
  `AuthenticationStartedInfo`, `AuthenticationStoppedInfo`,
  `AuthenticationSucceededInfo`, `AutofillId`, `AutofillValue`,
  `AutomaticZenRule` (with `ZenPolicy` and `ZenDeviceEffects`),
  `AwarePairingConfig`, `AwareParams`, `AwareResources`, `BackMotionEvent`,
  `BatteryProperty`, `BatterySaverPolicyConfig`,
  `BeginCreateCredentialRequest` (with `CallingAppInfo`),
  `BeginCreateCredentialResponse` (with `CreateEntry` and `RemoteEntry`),
  `BeginGetCredentialRequest` (with `BeginGetCredentialOption`),
  `BeginGetCredentialResponse` (with `CredentialProviderAction`),
  `BiometricSourceType`, `BlockingOption`, `BluetoothActivityEnergyInfo` (with
  `UidTraffic`), `BluetoothAudioConfig`, `BluetoothAvrcpPlayerSettings`,
  `BluetoothBatteryStats`, `BluetoothCodecConfig`, `BluetoothCodecStatus`,
  `BluetoothCodecType`, `BluetoothDevice`, `BluetoothDeviceFilter`,
  `BluetoothGattService` (with its characteristics, descriptors and included
  services), `BluetoothHapPresetInfo`, `BluetoothHeadsetClientCall`,
  `BluetoothHearingAid.AdvertisementServiceData`,
  `BluetoothHidDeviceAppQosSettings`, `BluetoothHidDeviceAppSdpSettings`,
  `BluetoothLeAudioCodecConfig`, `BluetoothLeAudioCodecStatus`,
  `BluetoothLeBroadcastMetadata` (with `BluetoothLeBroadcastSubgroup`,
  `BluetoothLeBroadcastChannel`, `BluetoothLeAudioCodecConfigMetadata` and
  `BluetoothLeAudioContentMetadata`), `BluetoothLeBroadcastReceiveState`,
  `BluetoothLeBroadcastSettings`, `BluetoothLeCall`,
  `BluetoothLeDeviceFilter`, `BluetoothLeScanFilter`, `BluetoothLeScanResult`,
  `BluetoothLeScanSettings`, `BluetoothQualityReport`, `BufferConstraint`,
  `BufferConstraints`, `CameraAttributes`, `CapInfo`, `CellularBatteryStats`,
  `ChangedPackages`, `ChannelSoundingParams`, `Checksum`,
  `CinematicEffectRequest`, `CinematicEffectResponse`, `CivicLocation`,
  `ClassificationsRequest`, `ClearCredentialStateRequest`,
  `ClientWindowFrames`, `ClipData` (with `ClipDescription`),
  `CoexUnsafeChannel`, `CombinedVibration`, `CompletionInfo`, `ComponentName`,
  `Condition`, `ContentCaptureOptions`, `ContentSelection`, `ContextHubInfo`
  (with `MemoryRegion`), `ContextHubMessage`, `ConversationActions.Request`
  (with `Message`), `ConversationChannel`, `ConversationStatus`,
  `CoolingDevice`, `CorrectionInfo`, `CpuUsageInfo`,
  `CreateCredentialRequest`, `CreateCredentialResponse`, `Credential`,
  `CredentialDescription` (with `CredentialEntry`),
  `CredentialProviderClearCredentialStateRequest`, `CredentialProviderInfo`,
  `CursorAnchorInfo` (with `SparseRectFArray`, `EditorBoundsInfo` and
  `TextAppearanceInfo`), `DataRemovalRequest`, `DataShareRequest`,
  `DeviceStateInfo` (with `DeviceState`), `DiskInfo`,
  `DisplayAreaAppearedInfo`, `DisplayAreaInfo`, `DisplayShape`,
  `DistanceMeasurementMethod`, `DistanceMeasurementParams`,
  `DistanceMeasurementResult`, `DomainOwner`, `DomainSet`,
  `DomainVerificationInfo`, `DomainVerificationUserState`, `DragEvent`,
  `DropBoxManager.Entry`, `EditorInfo`, `ExternalTimeSuggestion`,
  `ExternalVibration`, `ExtractedText`, `ExtractedTextRequest`, `Face`,
  `FaceAuthenticateOptions`, `FaceSensorPropertiesInternal`, `Fingerprint`,
  `GameModeConfiguration`, `GameModeInfo`, `GameState`,
  `GeofenceHardwareMonitorEvent`, `GeofenceHardwareRequestParcelable`,
  `GetCandidateCredentialsResponse` (with the `CredentialSelection` types),
  `GetCredentialRequest` (with `CredentialOption`), `GetCredentialResponse`,
  `GetValueRequest`, `GetValueResult` (with `SettingsPreferenceValue` and
  `SettingsPreferenceMetadata`), `GpsBatteryStats`, `HdmiDeviceInfo`,
  `HealthStatsParceler`, `HostUsiVersion`, `HotwordAudioStream`,
  `HotwordDetectedResult`, `HotwordDetectionServiceFailure`,
  `HotwordRejectedResult`, `HubEndpointInfo` (with `HubServiceInfo`),
  `HubInfo` (with `VendorHubInfo`), `HubMessage`,
  `ImeOnBackInvokedDispatcher`, `ImeTracker.Token`, `InlineSuggestion`,
  `InlineSuggestionInfo`, `InlineSuggestionsRequest` (with
  `InlinePresentationSpec`), `InlineSuggestionsResponse`, `InputBinding`,
  `InputBindResult`, `InputChannel`, `InputConnectionCommandHeader`,
  `InputContentInfo`, `InputDeviceIdentifier`, `InputEvent`,
  `InputMethodInfo`, `InputMethodInfoSafeList`, `InputMethodSubtype`,
  `InputMonitor`, `InputSensorInfo`, `InputTransferToken`, `Insets`,
  `InsetsSourceControl`, `InsetsSourceControl.Array`, `InsetsState` (with
  `InsetsSource`, `DisplayCutout` and `PrivacyIndicatorBounds`),
  `InstallSourceInfo`, `InstanceId`, `InstantAppRequestInfo`, `IntentSender`,
  `InterfaceConfiguration`, `IpConfiguration` (with `StaticIpConfiguration`,
  `LinkAddress` and `ProxyInfo`), `IpPrefix`, `KeyboardLayout`,
  `KeyboardLayoutSelectionResult`, `KeyEvent`, `KeyGlyphMap`, `KeyguardState`,
  `LauncherUserInfo`, `Light`, `LightState`, `LocaleConfig`, `Location`,
  `LocationTimeZoneAlgorithmStatus`, `LockscreenCredential`, `KeySet`,
  `MacAddress`, `MagnificationSpec`, `ManualTimeSuggestion`,
  `ManualTimeZoneSuggestion`, `MediaSyncEvent`, `Message`, `Messenger`,
  `MetadataRequest`, `MetadataResult`, `ModuleInfo`, `MotionEvent`,
  `MscsParams`, `NanoApp`, `NanoAppBinary`, `NanoAppFilter`,
  `NanoAppInstanceInfo`, `NanoAppMessage`, `NanoAppState` (with
  `NanoAppRpcService`), `Network`, `NetworkKey` (with `WifiKey`),
  `NetworkPolicy`, `NetworkScorerAppData`, `NetworkTemplate`, `Notification`,
  `Notification.Action`, `NotificationHistory` (with
  `HistoricalNotification`), `NotificationListenerFilter`,
  `NotificationManager.Policy`, `NotificationRankingUpdate`,
  `NotificationStats`, `ObservingDevicePresenceRequest`,
  `OnBackInvokedCallbackInfo`, `OobData`, `OptionsCapInfo`, `OptionsCmdId`,
  `OptionsCmdStatus`, `OptionsSipResponse`, `OsuProvider`, `OuiKeyedData`,
  `OverlayInfo` (with `OverlayConstraint`), `PackageInfoLite` (with
  `VerifierInfo`), `PackageInstaller.InstallConstraints`,
  `PackageInstaller.PreapprovalDetails`, `PackageInstaller.SessionInfo`,
  `PackageInstaller.SessionParams` (with `DataLoaderParams`),
  `PackageManager.ComponentEnabledSetting`, `PackageManager.Property`,
  `PackageStats`, `ParcelableException`, `ParcelableHandwritingGesture`,
  `ParcelDuration`, `ParcelUuid`, `PasspointConfiguration`, `PendingIntent`,
  `PeriodicAdvertisingParameters`, `PeriodicAdvertisingReport`,
  `PermissionGroupInfo`, `Person`, `PointF`, `PowerSaveState`,
  `PrepareGetCredentialResponseInternal`, `PresCapInfo`, `PresCmdId`,
  `PresCmdStatus`, `PresPublishTriggerType`, `PresResInfo`,
  `PresResInstanceInfo`, `PresRlmiInfo`, `PresServiceInfo`, `PresSipResponse`,
  `PresSubscriptionState`, `PresTupleInfo`, `PrintJobId`, `PrintJobInfo` (with
  `PrintAttributes`, `PageRange` and `PrintDocumentInfo`), `PrinterId`,
  `ProgramSelector`, `PromptInfo`, `PublishConfig` (with
  `WifiAwareDataPathSecurityConfig`), `Query` (search),
  `RadioManager.BandConfig`, `RangingRequest` (with `ResponderConfig`),
  `RangingResult`, `RecommendationInfo`, `Rect`, `RectF`, `Region`,
  `RegisterCredentialDescriptionRequest`, `RemoteAnimationAdapter`,
  `RemoteAnimationDefinition`, `RemoteAnimationTarget`, `RemoteInput`,
  `RemoteLockscreenValidationResult`, `RemoteLockscreenValidationSession`,
  `RemoteTransition`, `RemoteViews`, `RemoteViews.RemoteCollectionItems`,
  `ResolverTarget`, `ResponderLocation`, `RoundedCorners` (with
  `RoundedCorner`), `RouteInfo`, `RssiCurve`, `ScoredNetwork`,
  `ScreenCapture.ScreenCaptureListener`, `SearchableInfo`, `SearchContext`,
  `SearchSessionId`, `SearchTargetEvent`, `SelectionEvent`,
  `SelectionsRequest`, `SensorPropertiesInternal` (with
  `ComponentInfoInternal`), `SetValueRequest`, `SetValueResult`,
  `SharedLibraryInfo`, `SharedMemory`, `ShortcutInfo`, `SigningDetails`,
  `SizeConfigurationBuckets`, `Slice` (with its items, `Slice.Item`),
  `SliceSpec`, `SmartspaceConfig`, `SmartspaceSessionId`, `SmartspaceTarget`
  (with `SmartspaceAction` and `SmartspaceTemplateData`),
  `SmartspaceTargetEvent`, `SnoozeCriterion`, `SoftApCapability`,
  `SoftApConfiguration`, `SoftApInfo`, `SoftApState` (with
  `TetheringRequest`), `SoundTrigger.ConfidenceLevel`,
  `SoundTrigger.GenericRecognitionEvent`, `SoundTrigger.GenericSoundModel`,
  `SoundTrigger.Keyphrase`, `SoundTrigger.KeyphraseRecognitionEvent`,
  `SoundTrigger.KeyphraseRecognitionExtra`,
  `SoundTrigger.KeyphraseSoundModel`, `SoundTrigger.ModelParamRange`,
  `SoundTrigger.ModuleProperties`, `SoundTrigger.RecognitionConfig`,
  `SoundTrigger.RecognitionEvent`, `SoundTriggerFailure`, `SpellCheckerInfo`,
  `SpellCheckerSubtype`, `StartingWindowInfo`, `StartingWindowRemovalInfo`,
  `StatusBarNotification`, `StatusCode` (IMS UCE), `StorageStats`,
  `StorageVolume`, `SubscribeConfig`, `SubscriptionPlan` (with
  `RecurrenceRule`), `Suggestion`, `Surface`, `SurfaceControl`,
  `SurfaceControl.Transaction` (only with nothing to change),
  `SurfaceControlViewHost.SurfacePackage`, `SurroundingText`,
  `SuspendDialogInfo`, `SyncableFlag`, `SyncAdapterType`, `SyncInfo`,
  `SyncRequest`, `SyncStatusInfo`, `TaskFragmentOperation` (with
  `TaskFragmentCreationParams`, `TaskFragmentAnimationParams` and
  `TaskFragmentOrganizerToken`), `TaskFragmentTransaction` (with
  `TaskFragmentInfo` and `TaskFragmentParentInfo`), `TelephonyTimeSuggestion`,
  `TelephonyTimeZoneAlgorithmStatus`, `TelephonyTimeZoneSuggestion`,
  `Temperature`, `TextAttribute`, `TextClassification.Request`,
  `TextClassificationContext`, `TextClassificationSessionId`,
  `TextClassifierEvent`, `TextInfo`, `TextLanguage.Request`, `TextLinks`,
  `TextLinks.Request`, `TextSelection.Request`, `TexturedMesh`, `Tile`,
  `Time`, `TimeCapabilities`, `TimeCapabilitiesAndConfig`,
  `TimeConfiguration`, `TimerStat`, `TimeState`, `TimeZoneCapabilities`,
  `TimeZoneCapabilitiesAndConfig`, `TimeZoneConfiguration`,
  `TimeZoneDetectorStatus`, `TimeZoneProviderStatus`, `TimeZoneState`,
  `TouchCalibration`, `TransitionInfo`, `TransitionRequestInfo`,
  `TranslationContext` (with `TranslationSpec` and `ActivityId`),
  `TransportBlockFilter`, `TwtRequest`, `UceLong`, `UnixEpochTime`,
  `UnregisterCredentialDescriptionRequest`, `Uri`, `UsageEvents`,
  `UsageEventsQuery`, `UsbAccessory`, `UsbDevice` (with `UsbConfiguration`,
  `UsbInterface` and `UsbEndpoint`), `UserHandle`, `UserInfo`,
  `UserManager.EnforcingUser`, `UserProperties`, `VerifiedInputEvent`,
  `VerifierDeviceIdentity`, `VerifyCredentialResponse`, `VersionedPackage`,
  `VibrationAttributes`, `VibratorInfo`, `VirtualCameraConfig` (with
  `VirtualCameraStreamConfig`), `VirtualDevice`, `VirtualDpadConfig`,
  `VirtualKeyboardConfig`, `VirtualKeyEvent`, `VirtualMouseButtonEvent`,
  `VirtualMouseConfig`, `VirtualMouseRelativeEvent`,
  `VirtualMouseScrollEvent`, `VirtualNavigationTouchpadConfig`,
  `VirtualRotaryEncoderConfig`, `VirtualRotaryEncoderScrollEvent`,
  `VirtualSensor`, `VirtualSensorEvent`, `VirtualStylusButtonEvent`,
  `VirtualStylusConfig`, `VirtualStylusMotionEvent`, `VirtualTouchEvent`,
  `VirtualTouchscreenConfig`, `VisualQueryAttentionResult`,
  `VisualQueryDetectedResult`, `VisualQueryDetectionServiceFailure`,
  `VoiceInteractor.PickOptionRequest.Option`, `VoiceInteractor.Prompt`,
  `VolumeInfo`, `VolumeRecord`, `VpnConfig`, `VpnProfile`,
  `Vr2dDisplayProperties`, `WakeLockStats`,
  `WalletServiceEventListenerRequest`, `WallpaperColors`,
  `WallpaperDescription`, `WallpaperInfo`, `WebViewProviderInfo`,
  `WifiActivityEnergyInfo`, `WifiAvailableChannel`,
  `WifiAwareCharacteristics`, `WifiAwareConfigRequest`, `WifiBatteryStats`,
  `WifiClient`, `WifiConfiguration` (with `WifiEnterpriseConfig` and
  `SecurityParams`), `WifiConnectedSessionInfo`, `WifiDeviceFilter`,
  `WifiInfo` (with `SupplicantState`), `WifiManager.AddNetworkResult`,
  `WifiNetworkSelectionConfig`, `WifiNetworkSpecifier`,
  `WifiNetworkSuggestion`, `WifiP2pDeviceList`, `WifiP2pGroupList`,
  `WifiP2pInfo`, `WifiP2pGroup` (with `WifiP2pDevice` and `WifiP2pWfdInfo`),
  `WifiScanner.PnoSettings`, `WifiScanner.ScanData`,
  `WifiScanner.ScanSettings`, `WifiScanResult` (with `MloLink`), `WifiSsid`,
  `WifiUsabilityStatsEntry`, `WifiUsdCharacteristics`, `WifiUsdPublishConfig`,
  `WifiUsdSubscribeConfig`, `WindowContainerTransaction` (with
  `InsetsFrameProvider`), `WindowManager.LayoutParams`, and `WorkSource`. The
  two `ScanResult`s and Bluetooth's `ScanSettings` are named for their
  package, since Java uses each name in both Bluetooth and Wi-Fi, and
  Bluetooth's `ScanFilter` is named to match.
- `ResolveInfo`, with the package manager types inside it: `ActivityInfo`,
  `ServiceInfo`, `ProviderInfo`, `ApplicationInfo` and `IntentFilter`, which
  are also usable on their own. An `ApplicationInfo` carrying shared library
  details cannot be read.
- `PackageInfo`, with `PermissionInfo`, `InstrumentationInfo`, `SigningInfo`,
  `Signature`, `FeatureInfo`, `FeatureGroupInfo`, `ConfigurationInfo` and
  `Attribution`. Inside a `PackageInfo` the
  components' applications are written as back-references to its own, as
  Java does, and are resolved when read; elsewhere a back-reference cannot be
  read. Signing public keys stay as the serialized `Bundle.Value`s Java
  wrote.
- `ActivityManager.RunningTaskInfo`, with `TaskInfo` and the types inside it,
  which are also usable on their own: `ActivityManager.TaskDescription`,
  `Configuration` (with `WindowConfiguration` and `LocaleList`),
  `PictureInPictureParams` (with `RemoteAction` and `Rational`), `Icon` (with
  `ColorStateList`), `AppCompatTaskInfo`, `CameraCompatTaskInfo`, `LocusId`,
  `Point` and `WindowContainerToken`.
- `Bitmap`, with `Gainmap`, and bitmap `Icon`s. Pixels sent in place are
  copied; pixels sent in shared memory stay as the received descriptor, which
  `pixelData()` maps to read and `close()` closes. Bitmaps are written in
  place, or pass a shared memory descriptor on.
- `NotificationChannel`, with `AudioAttributes` and `VibrationEffect`, which
  are also usable on their own. A vibration effect needs Android 12 or later.
- `NotificationChannelGroup`. From Android 14 its channels travel in a
  `ParceledListSlice`; when some did not fit, `channels` holds those that did
  and `try await group.allChannels()` fetches the rest from the sender.
- `AndroidFuture`, typed or not, for results sent back through one-way calls.
  Create one with `AndroidFuture.pending()`, pass it, and await
  `completion.value`; answer one that arrived with `complete(_:)` or
  `fail(_:)`. Values are `Bundle.Value`s, since the wire does not carry the
  type argument; decode a parcelable one with `value.parcelable(as:)`. A Java
  exception arrives as `AndroidFuture.RemoteError`, except framework
  exceptions written as parcelables, which cannot be read.
- `Intent`. Its layout follows `AndroidRelease.current` unless
  `Intent.layout` is set; its `ClipData` always follows
  `AndroidRelease.current`.
- `List`, for AIDL's untyped `List`: elements that are `Bundle.Value`s.
- `Map`, for AIDL's untyped `Map`: ordered entries whose keys and values
  are `Bundle.Value`s.
- `ParceledListSlice`, typed or not. AIDL rarely names its element type, so a
  received slice stays undecoded until `elements(as:)` is given one, such as
  `try await slice.elements(as: Intent.self)`; that call also fetches the
  elements that did not fit in the reply from the sender. Element types
  conform to `JavaParcelable`, which adds their Java class name; the framework
  parcelables here already do. Create one to send with
  `ParceledListSlice(elements)`. A slice must be the last value read from its
  parcel, so a stub cannot be generated for a method taking one before other
  arguments, though a client can. A parcelable holding a slice among its
  fields knows the element type and reads it in place with
  `ParceledListSlice(from: &reader, elementType:)`.
- `ResultReceiver`, which can be created from a closure to receive result
  codes and data, or used to send them with `send(_:_:)`.
- `RemoteCallback`, which can also be created from a closure to receive a
  result, or used to send one with `sendResult(_:)`.
- `Bundle`, which decodes every value type `Parcel` can write without Java
  classes. Parcelables, lists and maps inside it are kept as their bytes,
  without any binders they contain. On Android 11 and 12 these have no length
  on the wire, so only common parcelables, such as `ApplicationInfo`, `Icon`
  and `PendingIntent`, can be read there. `PersistableBundle` has the same
  layout and values.
- `Notification`, `StatusBarNotification` and `NotificationRankingUpdate`.
  Extras that cannot be decoded, such as ones nested too deeply, are kept as
  their bytes in `undecodedExtras`. Ranking updates are read in both of Java's
  forms but can only be written for Android 11 through 14, since later releases
  use shared memory.
- `RemoteViews`, for widgets and custom notification layouts: a layout and the
  `RemoteViews.Action`s to run on it. Bitmaps are given to the actions that
  show them and written once.
- `ParcelFileDescriptor` and `CharSequence`, which also implement AIDL's
  built-in types of those names. `ParcelFileDescriptor` does not own its
  descriptors: close the ones you read from a parcel that came through the
  driver. `CharSequence` carries every span Java can send, such as bold text,
  colors and links, and can be written as a string literal when it has none.
  Use its `string` for the text alone.

Types that can contain their own kind, such as bundles in bundles or an intent
in another's clip data, are read up to 24 levels deep. Anything deeper throws
`ParcelNestingError`, so that a sender cannot overflow the reader's stack.

Pass `--framework-parcelables`, or set the plugin's `frameworkParcelables` to
`true`, to register all of them and import `AndroidFramework` in the generated
source. Add the `AndroidFramework` product to the target that compiles the
bindings. In a file that also imports Foundation, write
`AndroidFramework.Bundle` and `AndroidFramework.Notification`.

AIDL enums generate `RawRepresentable` Swift structs with named static values.
Their `byte`, `int`, or `long` backing determines the wire encoding, and unknown
raw values can round-trip through generated methods. Generate imported enums
separately alongside their interfaces.
Enum arrays use the backing type's array encoding, including packed bytes
for byte-backed enums. Nullable enum arrays preserve a null array.
Parcelable enum fields and union enum variants use the scalar backing encoding.
Parcelable fields can default to a named enum member and otherwise start at
raw value zero.

AIDL unions generate Swift enums with associated values. String and
primitive-array variants can be nullable.
The wire tag follows declaration order and only the active value is encoded.
Generate imported unions separately alongside their interfaces.

For Stable AIDL, pass `--interface-version` and `--interface-hash` to emit the
corresponding metadata transactions. Supply the version and hash for the
interface snapshot you compiled. The generated stub returns those values,
and the proxy queries the remote interface at the reserved transaction codes.

Use `--client-method <name>` to generate a client for selected methods of a
larger interface. Repeat the option for multiple methods. Generation still
analyzes the full AIDL definition and preserves each selected method's
original transaction code. The output includes the selected protocol and
proxy. For example, select `getWifiEnabledState` from AOSP's `IWifiManager`
using its normal include roots.

Generated proxies accept any `IBinder`, including the `RemoteProxy` returned
by Binder service lookup. For example, if a service implements the generated
`IEcho` interface:

```swift
import Binder

let connection = try BinderConnection(path: "/dev/binder")
if let service = try await connection.checkService(named: "echo") {
    let echo = IEchoProxy(remote: service)
    print(try await echo.echo(42))
}
```

### SwiftPM build tool plugin

Add the `AIDLPlugin` plugin and the `Binder` product to the target that uses
the generated bindings. Put `aidl-config.json` in that target's source directory.
For example:

```json
{
  "sources": ["AIDL/demo/IEcho.aidl", "AIDL/demo/Chunk.aidl"],
  "includePaths": ["AIDL"],
  "interfaceMetadata": {
    "AIDL/demo/IEcho.aidl": { "version": 3, "hash": "notfrozen" }
  }
}
```

Paths are relative to the target's source directory. Use `preprocessedPaths`
for optional SDK declaration files. List each declaration you want emitted
under `sources`. The optional `interfaceMetadata` object uses those same paths
to configure Stable AIDL version or hash transactions per interface.
The optional `clientMethods` object maps source paths to arrays of method names.
Set the optional `frameworkParcelables` to `true` to use the `AndroidFramework`
parcelables.
Use distinct filenames. Add `aidl-config.json` and `AIDL`
to the target's `exclude` list so SwiftPM leaves them to the plugin. The plugin
generates and compiles the Swift bindings during the build.

### Binder objects and callbacks

`IBinder` maps to `any IBinder`, and a parameter or result of an AIDL
interface type maps to `any` of that interface's generated protocol. Both
become optional with `@nullable`. They are written with libbinder's strong
binder layout. Generate each referenced interface separately alongside the
interface that uses it.

To pass a callback, subclass the callback interface's generated stub and pass
an instance. Binder hosts it on the connection the call goes out on, and
calls from the service are delivered to it while that connection serves
transactions. A received binder becomes the local object when it implements
the interface in this process, and a generated proxy otherwise.
`ICallbackProxy.interface(for:)` performs the same conversion for any
`IBinder`. Arrays and lists of binders, and binder fields in parcelables and
unions, are not generated yet.

## CMake

For a system image (Buildroot and the like), `CMakeLists.txt` builds `AIDLCore`
and `AndroidFramework` as shared libraries, installed where the compiler finds
its own modules, and `aidl-swift` with `-DAIDL_BUILD_TOOL=ON` (the default).
Binder and ArgumentParser are the installed ones.

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
cmake --install build --prefix /usr
```

## Android

Cross-compile with the official [Swift SDK for Android](https://www.swift.org/documentation/articles/swift-sdk-for-android-getting-started.html),
which needs the matching Swift toolchain (6.4.3) and Android NDK r30. CI builds
the package and its tests this way for `aarch64`, `x86_64` and `armv7`:

```sh
swift sdk install https://download.swift.org/swift-6.4.3-release/android-sdk/swift-6.4.3-RELEASE/swift-6.4.3-RELEASE_android.artifactbundle.tar.gz \
  --checksum a78839edf4ec161e03b9f1e22a0ef94e565ece3f3ce5c03e3c79246c6b71f0a9
export ANDROID_NDK_HOME=/path/to/android-ndk-r30
swift build --swift-sdk swift-6.4.3-RELEASE_android --triple aarch64-unknown-linux-android28
```

The SDK ships swift-testing only as a shared library, so build tests without
`--static-swift-stdlib`.

## Android framework smoke client

Fetch the AOSP corpus and build the client with SwiftPM:

```sh
./Scripts/fetch-aosp-aidl.sh
swift build --package-path Examples/FrameworkClient
```

On a host with access to the Android framework Binder device, run:

```sh
swift run --package-path Examples/FrameworkClient FrameworkClient /dev/binder
```

Use the device node for the Android framework Binder context. The example
looks up `wifi` and `bluetooth_manager` and prints the raw states returned by
`getWifiEnabledState` and `getState`. Run against an Android image whose
interface definitions match the fetched AOSP sources. Use a shared AOSP tag
or a per-project revision file when the image was built from pinned sources.

With an AOSP `aidl` executable available, compare the smoke client's generated
transaction IDs with that compiler for the same corpus:

```sh
AOSP_AIDL=/absolute/path/to/aidl swift test --filter comparesAOSPClientTransactions
```

## AOSP parser corpus

Run these commands from the repository root:

```sh
./Scripts/fetch-aosp-aidl.sh
swift test --filter parsesAOSPCorpus
swift test --filter resolvesAOSPInterfaces
```

The script refreshes sparse checkouts from AOSP `main` and prints each project's
commit. The corpus lives under the ignored `.build/aosp-aidl` directory. It
includes framework, Wi-Fi, and Bluetooth sources, exported Connectivity and
modules-utils dependencies, and the public SDK's preprocessed `framework.aidl`.

To fetch a branch or tag shared by all six AOSP repositories, pass
`--ref <branch-or-tag>`. To record and replay exact project commits, use:

```sh
./Scripts/fetch-aosp-aidl.sh > aosp-revisions.txt
./Scripts/fetch-aosp-aidl.sh --revisions aosp-revisions.txt
```

The revision file contains one repository path and full commit hash per line.

Both tests run with `swift test` whenever the corpus directory exists. The
parser test checks each file independently. The resolution test checks
`IWifiManager`, `IBluetoothManager`, and `IBluetooth` with their include roots
and SDK declarations. To pass preprocessed SDK declarations to the CLI, use
`aidl-swift check -p <framework.aidl> -I <include-directory> <source.aidl>`.

To measure how much of the corpus the Swift generator supports, run:

```sh
AIDL_COVERAGE=1 swift test --filter reportsAOSPGenerationCoverage
```

The report counts the framework, modules-utils, Wi-Fi, and Bluetooth
interfaces that generate whole, and the methods that generate on their own
as selected client methods. It also tallies the errors and AIDL types that
block generation. Set `AIDL_COVERAGE_REPORT` to a file path to also write the
report there. CI runs it against AOSP `main` and adds it to the job summary.
