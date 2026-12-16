import AIDLCore
import AndroidFramework
import Binder
import Foundation
import Synchronization
import Testing

// MARK: - Layouts

/// Each type writes exactly what its Java `writeToParcel` writes.
@Test func frameworkParcelablesMatchJavaLayouts() throws {
    var expected = Parcel()
    expected.append("00:11:22:AA:BB:CC")
    expected.append(Int32(1))
    try expectLayout(BluetoothDevice(address: "00:11:22:AA:BB:CC", addressType: .random), expected)

    expected = Parcel()
    expected.append("com.example")
    expected.append("com.example.Service")
    try expectLayout(ComponentName(packageName: "com.example", className: "com.example.Service"), expected)

    expected = Parcel()
    expected.append(Int64(0x123E_4567_E89B_12D3))
    expected.append(Int64(bitPattern: 0xA456_4266_1417_4000))
    try expectLayout(ParcelUuid(UUID(uuidString: "123e4567-e89b-12d3-a456-426614174000")!), expected)

    expected = Parcel()
    expected.append(Int32(10))
    try expectLayout(UserHandle(identifier: 10), expected)

    expected = Parcel()
    expected.append("someone@example.com")
    expected.append("com.example")
    expected.appendNullString()
    try expectLayout(Account(name: "someone@example.com", type: "com.example"), expected)

    expected = Parcel()
    expected.append("someone@example.com")
    expected.append("com.example")
    expected.append("access")
    try expectLayout(Account(name: "someone@example.com", type: "com.example", accessID: "access"), expected)
}

private func expectLayout<Value: BinderParcelable & Equatable>(_ value: Value, _ expected: Parcel) throws {
    var parcel = Parcel()
    try value.write(to: &parcel)
    #expect(parcel.bytes == expected.bytes, "\(Value.self) layout")
    var reader = parcel.reader()
    #expect(try Value(from: &reader) == value)
    #expect(reader.isAtEnd)
}

/// `AttributionSourceState` as the AIDL Java backend writes it: a size, then
/// the fields, with the token as a binder object and `next` as a typed array.
@Test func attributionSourceMatchesStateLayout() throws {
    let token = BinderStub(descriptor: "android.content.IAttributionToken")
    let forwarded = AttributionSource(uid: 10_002, packageName: "com.example.next")
    let source = AttributionSource(
        pid: 4321, uid: 10_001, packageName: "com.example", attributionTag: nil,
        token: token, renouncedPermissions: ["android.permission.CAMERA"], next: [forwarded]
    )

    var nested = Parcel()
    try forwarded.write(to: &nested)
    var fields = Parcel()
    fields.append(Int32(4321))
    fields.append(Int32(10_001))
    fields.append(Int32(0))
    fields.append("com.example")
    fields.appendNullString()
    fields.appendStrongBinder(token)
    fields.append(Int32(1))
    fields.append("android.permission.CAMERA")
    fields.append(Int32(1))
    fields.append(Int32(1))
    var expected = Parcel()
    expected.append(Int32(4 + fields.count + nested.count))

    var parcel = Parcel()
    parcel.append(Int32(99))  // the size must count from where the object starts
    try source.write(to: &parcel)
    #expect(Array(parcel.bytes[4 ..< 8]) == expected.bytes)
    #expect(Array(parcel.bytes[8 ..< 8 + fields.count]) == fields.bytes)
    #expect(Array(parcel.bytes[(8 + fields.count)...]) == nested.bytes)
    // The token is a kernel object at its real position.
    #expect(parcel.objectOffsets == fields.objectOffsets.map { 8 + $0 })

    var reader = parcel.reader()
    _ = try reader.readInt32()
    let decoded = try AttributionSource(from: &reader)
    #expect(decoded == source)
    #expect(decoded.token === token)
    #expect(reader.isAtEnd)
}

/// Size, three ints, two null strings, a null binder and its stability, a null
/// string array, and an array count.
private let emptyStateSize: Int32 = 4 * 4 + 2 * 4 + 28 + 4 + 4

@Test func attributionSourceToleratesOtherVersions() throws {
    // Older: only pid and uid. The rest take their AIDL defaults.
    var older = Parcel()
    older.append(Int32(12))
    older.append(Int32(7))
    older.append(Int32(10_001))
    older.append(Int32(42))  // the next value in the parcel
    var reader = older.reader()
    #expect(try AttributionSource(from: &reader) == AttributionSource(pid: 7, uid: 10_001))
    #expect(try reader.readInt32() == 42)

    // Newer: an unknown trailing field is skipped.
    var newer = Parcel()
    newer.append(emptyStateSize + 4)
    newer.append(Int32(-1)); newer.append(Int32(10_001)); newer.append(Int32(0))
    newer.appendNullString(); newer.appendNullString()
    newer.appendStrongBinder(nil)
    newer.append(Int32(-1))
    newer.append(Int32(0))
    newer.append(Int32(5))  // a field this version does not know
    newer.append(Int32(42))
    reader = newer.reader()
    #expect(try AttributionSource(from: &reader) == AttributionSource(uid: 10_001))
    #expect(try reader.readInt32() == 42)

    // A null `next` array, as Java writes an unset one, reads as empty.
    var nullNext = Parcel()
    nullNext.append(emptyStateSize)
    nullNext.append(Int32(-1)); nullNext.append(Int32(-1)); nullNext.append(Int32(0))
    nullNext.appendNullString(); nullNext.appendNullString()
    nullNext.appendStrongBinder(nil)
    nullNext.append(Int32(-1))
    nullNext.append(Int32(-1))
    reader = nullNext.reader()
    #expect(try AttributionSource(from: &reader) == AttributionSource())

    var tooSmall = Parcel()
    tooSmall.append(Int32(2))
    #expect(throws: ParcelError.invalidLength(2)) { try decode(AttributionSource.self, tooSmall) }
}

@Test func parcelUuidBridgesFoundationUUID() {
    let uuid = UUID()
    #expect(ParcelUuid(uuid).uuid == uuid)
    let fixed = try! #require(UUID(uuidString: "00000000-0000-0000-8000-000000000001"))
    #expect(ParcelUuid(fixed) == ParcelUuid(mostSignificantBits: 0, leastSignificantBits: Int64.min + 1))
}

@Test func frameworkParcelablesRejectWhatJavaRejects() {
    var nullAddress = Parcel()
    nullAddress.appendNullString()
    nullAddress.append(Int32(0))
    #expect(throws: ParcelError.invalidLength(-1)) { try decode(BluetoothDevice.self, nullAddress) }

    var nullClass = Parcel()
    nullClass.append("com.example")
    nullClass.appendNullString()
    #expect(throws: ParcelError.invalidLength(-1)) { try decode(ComponentName.self, nullClass) }

    var emptyName = Parcel()
    emptyName.append("")
    emptyName.append("com.example")
    emptyName.appendNullString()
    #expect(throws: ParcelError.invalidLength(-1)) { try decode(Account.self, emptyName) }
}

@Test func unknownAddressTypesAreKept() throws {
    var parcel = Parcel()
    parcel.append("00:11:22:AA:BB:CC")
    parcel.append(Int32(7))
    #expect(try decode(BluetoothDevice.self, parcel).addressType.rawValue == 7)
}

private func decode<Value: BinderParcelable>(_ type: Value.Type, _ parcel: Parcel) throws -> Value {
    var reader = parcel.reader()
    return try Value(from: &reader)
}

/// The catalog the generator registers and the types the library provides
/// stay in step.
@Test func frameworkCatalogMatchesLibrary() {
    let implemented: [String: any BinderParcelable.Type] = [
        "android.accounts.Account": Account.self,
        "android.bluetooth.BluetoothDevice": BluetoothDevice.self,
        "android.content.AttributionSource": AttributionSource.self,
        "android.content.ComponentName": ComponentName.self,
        "android.os.Bundle": AndroidFramework.Bundle.self,
        "android.os.ParcelFileDescriptor": ParcelFileDescriptor.self,
        "android.net.Uri": Uri.self,
        "android.app.PendingIntent": PendingIntent.self,
        "android.graphics.Rect": Rect.self,
        "android.os.PersistableBundle": PersistableBundle.self,
        "android.print.PrintJobId": PrintJobId.self,
        "android.app.prediction.AppPredictionSessionId": AppPredictionSessionId.self,
        "android.content.IntentSender": IntentSender.self,
        "android.print.PrinterId": PrinterId.self,
        "com.android.ims.internal.uce.common.StatusCode": StatusCode.self,
        "android.os.RemoteCallback": RemoteCallback.self,
        "android.view.inputmethod.ImeTracker.Token": ImeTracker.Token.self,
        "android.os.WorkSource": WorkSource.self,
        "android.view.autofill.AutofillId": AutofillId.self,
        "com.android.internal.inputmethod.InputConnectionCommandHeader": InputConnectionCommandHeader.self,
        "java.lang.CharSequence": AndroidFramework.CharSequence.self,
        "java.util.List": AndroidFramework.List.self,
        "java.util.Map": AndroidFramework.Map.self,
        "android.content.Intent": Intent.self,
        "android.content.pm.ParceledListSlice": ParceledListSlice.self,
        "com.android.modules.utils.ParceledListSlice": ParceledListSlice.self,
        "com.android.internal.infra.AndroidFuture": AndroidFuture.self,
        "android.content.IntentFilter": IntentFilter.self,
        "android.content.pm.ActivityInfo": ActivityInfo.self,
        "android.content.pm.ApplicationInfo": ApplicationInfo.self,
        "android.content.pm.ProviderInfo": ProviderInfo.self,
        "android.content.pm.ResolveInfo": ResolveInfo.self,
        "android.content.pm.ServiceInfo": ServiceInfo.self,
        "android.view.inputmethod.CorrectionInfo": CorrectionInfo.self,
        "android.view.inputmethod.ExtractedText": ExtractedText.self,
        "android.view.inputmethod.ExtractedTextRequest": ExtractedTextRequest.self,
        "android.view.inputmethod.InlineSuggestion": InlineSuggestion.self,
        "android.view.inputmethod.InlineSuggestionInfo": InlineSuggestionInfo.self,
        "android.view.inputmethod.InlineSuggestionsResponse": InlineSuggestionsResponse.self,
        "android.view.inputmethod.InputBinding": InputBinding.self,
        "android.view.inputmethod.InputContentInfo": InputContentInfo.self,
        "android.service.settings.preferences.GetValueRequest": GetValueRequest.self,
        "android.service.settings.preferences.MetadataRequest": MetadataRequest.self,
        "android.service.settings.preferences.MetadataResult": MetadataResult.self,
        "android.service.settings.preferences.SetValueRequest": SetValueRequest.self,
        "android.service.settings.preferences.SetValueResult": SetValueResult.self,
        "android.service.settings.preferences.GetValueResult": GetValueResult.self,
        "android.app.ApplicationStartInfo": ApplicationStartInfo.self,
        "android.app.AsyncNotedAppOp": AsyncNotedAppOp.self,
        "android.app.GameModeConfiguration": GameModeConfiguration.self,
        "android.app.GameModeInfo": GameModeInfo.self,
        "android.app.NotificationHistory": NotificationHistory.self,
        "android.app.RemoteLockscreenValidationSession": RemoteLockscreenValidationSession.self,
        "android.app.Vr2dDisplayProperties": Vr2dDisplayProperties.self,
        "android.service.credentials.BeginCreateCredentialRequest": BeginCreateCredentialRequest.self,
        "android.service.credentials.BeginCreateCredentialResponse": BeginCreateCredentialResponse.self,
        "android.service.credentials.BeginGetCredentialRequest": BeginGetCredentialRequest.self,
        "android.service.credentials.BeginGetCredentialResponse": BeginGetCredentialResponse.self,
        "android.service.credentials.ClearCredentialStateRequest": CredentialProviderClearCredentialStateRequest.self,
        "android.hardware.biometrics.events.AuthenticationAcquiredInfo": AuthenticationAcquiredInfo.self,
        "android.hardware.biometrics.events.AuthenticationErrorInfo": AuthenticationErrorInfo.self,
        "android.hardware.biometrics.events.AuthenticationFailedInfo": AuthenticationFailedInfo.self,
        "android.hardware.biometrics.events.AuthenticationHelpInfo": AuthenticationHelpInfo.self,
        "android.hardware.biometrics.events.AuthenticationStartedInfo": AuthenticationStartedInfo.self,
        "android.hardware.biometrics.events.AuthenticationStoppedInfo": AuthenticationStoppedInfo.self,
        "android.hardware.biometrics.events.AuthenticationSucceededInfo": AuthenticationSucceededInfo.self,
        "android.app.time.ExternalTimeSuggestion": ExternalTimeSuggestion.self,
        "android.app.time.LocationTimeZoneAlgorithmStatus": LocationTimeZoneAlgorithmStatus.self,
        "android.app.time.TelephonyTimeZoneAlgorithmStatus": TelephonyTimeZoneAlgorithmStatus.self,
        "android.app.time.TimeCapabilities": TimeCapabilities.self,
        "android.app.time.TimeCapabilitiesAndConfig": TimeCapabilitiesAndConfig.self,
        "android.app.time.TimeConfiguration": TimeConfiguration.self,
        "android.app.time.TimeState": TimeState.self,
        "android.app.time.TimeZoneCapabilities": TimeZoneCapabilities.self,
        "android.app.time.TimeZoneCapabilitiesAndConfig": TimeZoneCapabilitiesAndConfig.self,
        "android.app.time.TimeZoneConfiguration": TimeZoneConfiguration.self,
        "android.app.time.TimeZoneDetectorStatus": TimeZoneDetectorStatus.self,
        "android.app.time.TimeZoneState": TimeZoneState.self,
        "android.app.timedetector.TelephonyTimeSuggestion": TelephonyTimeSuggestion.self,
        "android.app.timezonedetector.TelephonyTimeZoneSuggestion": TelephonyTimeZoneSuggestion.self,
        "android.service.timezone.TimeZoneProviderStatus": TimeZoneProviderStatus.self,
        "android.app.slice.Slice": Slice.self,
        "android.credentials.ClearCredentialStateRequest": ClearCredentialStateRequest.self,
        "android.credentials.CreateCredentialRequest": CreateCredentialRequest.self,
        "android.credentials.CreateCredentialResponse": CreateCredentialResponse.self,
        "android.credentials.CredentialDescription": CredentialDescription.self,
        "android.credentials.PrepareGetCredentialResponseInternal": PrepareGetCredentialResponseInternal.self,
        "android.credentials.RegisterCredentialDescriptionRequest": RegisterCredentialDescriptionRequest.self,
        "android.credentials.UnregisterCredentialDescriptionRequest": UnregisterCredentialDescriptionRequest.self,
        "android.credentials.GetCandidateCredentialsResponse": GetCandidateCredentialsResponse.self,
        "android.hardware.location.ActivityChangedEvent": ActivityChangedEvent.self,
        "android.hardware.location.GeofenceHardwareMonitorEvent": GeofenceHardwareMonitorEvent.self,
        "android.hardware.location.HubInfo": HubInfo.self,
        "android.hardware.location.NanoApp": NanoApp.self,
        "android.hardware.location.NanoAppBinary": NanoAppBinary.self,
        "android.hardware.location.NanoAppFilter": NanoAppFilter.self,
        "android.hardware.location.NanoAppInstanceInfo": NanoAppInstanceInfo.self,
        "android.hardware.location.NanoAppState": NanoAppState.self,
        "android.location.Location": Location.self,
        "android.view.textclassifier.ConversationActions.Request": ConversationActions.Request.self,
        "android.view.textclassifier.SelectionEvent": SelectionEvent.self,
        "android.view.textclassifier.TextClassification.Request": TextClassification.Request.self,
        "android.view.textclassifier.TextClassificationContext": TextClassificationContext.self,
        "android.view.textclassifier.TextClassifierEvent": TextClassifierEvent.self,
        "android.view.textclassifier.TextLanguage.Request": TextLanguage.Request.self,
        "android.view.textclassifier.TextLinks.Request": TextLinks.Request.self,
        "android.view.textclassifier.TextSelection.Request": TextSelection.Request.self,
        "android.os.BatteryProperty": BatteryProperty.self,
        "android.os.BluetoothBatteryStats": BluetoothBatteryStats.self,
        "android.os.CpuUsageInfo": CpuUsageInfo.self,
        "android.os.ExternalVibration": ExternalVibration.self,
        "android.os.Message": Message.self,
        "android.os.PowerSaveState": PowerSaveState.self,
        "android.os.UserManager.EnforcingUser": UserManager.EnforcingUser.self,
        "android.os.VibratorInfo": VibratorInfo.self,
        "android.os.WakeLockStats": WakeLockStats.self,
        "android.os.connectivity.CellularBatteryStats": CellularBatteryStats.self,
        "android.os.connectivity.GpsBatteryStats": GpsBatteryStats.self,
        "android.os.connectivity.WifiBatteryStats": WifiBatteryStats.self,
        "android.os.storage.StorageVolume": StorageVolume.self,
        "android.os.storage.VolumeInfo": VolumeInfo.self,
        "android.os.storage.VolumeRecord": VolumeRecord.self,
        "android.bluetooth.BluetoothHidDeviceAppQosSettings": BluetoothHidDeviceAppQosSettings.self,
        "android.bluetooth.BluetoothAudioConfig": BluetoothAudioConfig.self,
        "android.bluetooth.BluetoothCodecConfig": BluetoothCodecConfig.self,
        "android.bluetooth.BluetoothCodecStatus": BluetoothCodecStatus.self,
        "android.bluetooth.BluetoothCodecType": BluetoothCodecType.self,
        "android.bluetooth.BluetoothHearingAid.AdvertisementServiceData": BluetoothHearingAid.AdvertisementServiceData.self,
        "android.bluetooth.BluetoothHidDeviceAppSdpSettings": BluetoothHidDeviceAppSdpSettings.self,
        "android.bluetooth.BluetoothQualityReport": BluetoothQualityReport.self,
        "android.bluetooth.BufferConstraint": BufferConstraint.self,
        "android.bluetooth.BufferConstraints": BufferConstraints.self,
        "android.bluetooth.OobData": OobData.self,
        "android.bluetooth.le.ChannelSoundingParams": ChannelSoundingParams.self,
        "android.bluetooth.le.DistanceMeasurementMethod": DistanceMeasurementMethod.self,
        "android.bluetooth.le.DistanceMeasurementParams": DistanceMeasurementParams.self,
        "android.bluetooth.le.DistanceMeasurementResult": DistanceMeasurementResult.self,
        "android.bluetooth.le.PeriodicAdvertisingReport": PeriodicAdvertisingReport.self,
        "android.window.ClientWindowFrames": ClientWindowFrames.self,
        "android.window.DisplayAreaAppearedInfo": DisplayAreaAppearedInfo.self,
        "android.window.OnBackInvokedCallbackInfo": OnBackInvokedCallbackInfo.self,
        "android.window.RemoteTransition": RemoteTransition.self,
        "android.window.ScreenCapture.ScreenCaptureListener": ScreenCapture.ScreenCaptureListener.self,
        "android.window.SizeConfigurationBuckets": SizeConfigurationBuckets.self,
        "android.window.StartingWindowInfo": StartingWindowInfo.self,
        "android.window.StartingWindowRemovalInfo": StartingWindowRemovalInfo.self,
        "android.window.TaskFragmentTransaction": TaskFragmentTransaction.self,
        "android.window.TransitionRequestInfo": TransitionRequestInfo.self,
        "android.net.wifi.BlockingOption": BlockingOption.self,
        "android.net.wifi.MscsParams": MscsParams.self,
        "android.net.wifi.SoftApCapability": SoftApCapability.self,
        "android.net.wifi.WifiAvailableChannel": WifiAvailableChannel.self,
        "android.net.wifi.WifiConnectedSessionInfo": WifiConnectedSessionInfo.self,
        "android.net.wifi.WifiNetworkSpecifier": WifiNetworkSpecifier.self,
        "android.net.wifi.WifiNetworkSuggestion": WifiNetworkSuggestion.self,
        "android.net.wifi.WifiUsabilityStatsEntry": WifiUsabilityStatsEntry.self,
        "android.net.wifi.WifiScanner.PnoSettings": WifiScanner.PnoSettings.self,
        "android.net.wifi.WifiManager.AddNetworkResult": WifiManager.AddNetworkResult.self,
        "android.net.wifi.aware.AwareParams": AwareParams.self,
        "android.net.wifi.aware.AwareResources": AwareResources.self,
        "android.net.wifi.p2p.WifiP2pDeviceList": WifiP2pDeviceList.self,
        "android.net.wifi.p2p.WifiP2pGroupList": WifiP2pGroupList.self,
        "android.net.wifi.aware.Characteristics": WifiAwareCharacteristics.self,
        "android.net.wifi.aware.ConfigRequest": WifiAwareConfigRequest.self,
        "android.net.wifi.usd.Characteristics": WifiUsdCharacteristics.self,
        "android.net.wifi.usd.PublishConfig": WifiUsdPublishConfig.self,
        "android.net.wifi.usd.SubscribeConfig": WifiUsdSubscribeConfig.self,
        "android.net.wifi.twt.TwtRequest": TwtRequest.self,
        "android.net.wifi.hotspot2.OsuProvider": OsuProvider.self,
        "android.net.wifi.hotspot2.PasspointConfiguration": PasspointConfiguration.self,
        "android.net.wifi.SoftApState": SoftApState.self,
        "android.net.wifi.WifiInfo": WifiInfo.self,
        "android.net.wifi.rtt.RangingRequest": RangingRequest.self,
        "android.content.pm.ApkChecksum": ApkChecksum.self,
        "android.content.pm.ChangedPackages": ChangedPackages.self,
        "android.content.pm.Checksum": Checksum.self,
        "android.content.pm.InstallSourceInfo": InstallSourceInfo.self,
        "android.content.pm.LauncherUserInfo": LauncherUserInfo.self,
        "android.content.pm.PackageStats": PackageStats.self,
        "android.content.pm.PermissionGroupInfo": PermissionGroupInfo.self,
        "android.content.pm.SharedLibraryInfo": SharedLibraryInfo.self,
        "android.content.pm.SuspendDialogInfo": SuspendDialogInfo.self,
        "android.content.pm.UserProperties": UserProperties.self,
        "android.content.pm.VerifierDeviceIdentity": VerifierDeviceIdentity.self,
        "android.content.pm.PackageInstaller.PreapprovalDetails": PackageInstaller.PreapprovalDetails.self,
        "android.content.pm.PackageInstaller.SessionInfo": PackageInstaller.SessionInfo.self,
        "android.content.pm.PackageManager.ComponentEnabledSetting": PackageManager.ComponentEnabledSetting.self,
        "android.content.pm.PackageManager.Property": PackageManager.Property.self,
        "android.content.pm.verify.domain.DomainOwner": DomainOwner.self,
        "android.content.pm.verify.domain.DomainVerificationInfo": DomainVerificationInfo.self,
        "android.content.pm.verify.domain.DomainVerificationUserState": DomainVerificationUserState.self,
        "android.content.pm.PackageInfoLite": PackageInfoLite.self,
        "android.net.wifi.WifiClient": WifiClient.self,
        "android.hardware.input.HostUsiVersion": HostUsiVersion.self,
        "android.hardware.input.InputSensorInfo": InputSensorInfo.self,
        "android.hardware.input.KeyGlyphMap": KeyGlyphMap.self,
        "android.hardware.input.KeyboardLayoutSelectionResult": KeyboardLayoutSelectionResult.self,
        "android.hardware.input.VirtualDpadConfig": VirtualDpadConfig.self,
        "android.hardware.input.VirtualKeyboardConfig": VirtualKeyboardConfig.self,
        "android.hardware.input.VirtualMouseButtonEvent": VirtualMouseButtonEvent.self,
        "android.hardware.input.VirtualMouseConfig": VirtualMouseConfig.self,
        "android.hardware.input.VirtualMouseRelativeEvent": VirtualMouseRelativeEvent.self,
        "android.hardware.input.VirtualMouseScrollEvent": VirtualMouseScrollEvent.self,
        "android.hardware.input.VirtualNavigationTouchpadConfig": VirtualNavigationTouchpadConfig.self,
        "android.hardware.input.VirtualRotaryEncoderConfig": VirtualRotaryEncoderConfig.self,
        "android.hardware.input.VirtualRotaryEncoderScrollEvent": VirtualRotaryEncoderScrollEvent.self,
        "android.hardware.input.VirtualStylusButtonEvent": VirtualStylusButtonEvent.self,
        "android.hardware.input.VirtualStylusConfig": VirtualStylusConfig.self,
        "android.hardware.input.VirtualStylusMotionEvent": VirtualStylusMotionEvent.self,
        "android.hardware.input.VirtualTouchEvent": VirtualTouchEvent.self,
        "android.hardware.input.VirtualTouchscreenConfig": VirtualTouchscreenConfig.self,
        "android.app.smartspace.SmartspaceTargetEvent": SmartspaceTargetEvent.self,
        "android.app.smartspace.SmartspaceTarget": SmartspaceTarget.self,
        "android.content.pm.PackageInstaller.SessionParams": PackageInstaller.SessionParams.self,
        "android.net.wifi.SoftApInfo": SoftApInfo.self,
        "android.view.DragEvent": DragEvent.self,
        "android.view.inputmethod.InlineSuggestionsRequest": InlineSuggestionsRequest.self,
        "android.view.inputmethod.ParcelableHandwritingGesture": ParcelableHandwritingGesture.self,
        "android.view.translation.TranslationContext": TranslationContext.self,
        "android.window.BackMotionEvent": BackMotionEvent.self,
        "android.window.ImeOnBackInvokedDispatcher": ImeOnBackInvokedDispatcher.self,
        "android.graphics.PointF": PointF.self,
        "android.view.accessibility.AccessibilityNodeInfo": AccessibilityNodeInfo.self,
        "android.app.wallpaper.WallpaperDescription": WallpaperDescription.self,
        "android.companion.virtual.camera.VirtualCameraConfig": VirtualCameraConfig.self,
        "android.companion.virtual.sensor.VirtualSensor": VirtualSensor.self,
        "android.companion.virtual.sensor.VirtualSensorEvent": VirtualSensorEvent.self,
        "android.os.VibrationAttributes": VibrationAttributes.self,
        "android.view.RemoteAnimationTarget": RemoteAnimationTarget.self,
        "android.view.RemoteAnimationDefinition": RemoteAnimationDefinition.self,
        "android.view.RemoteAnimationAdapter": RemoteAnimationAdapter.self,
        "android.os.CombinedVibration": CombinedVibration.self,
        "android.view.inputmethod.EditorInfo": EditorInfo.self,
        "android.view.inputmethod.SurroundingText": SurroundingText.self,
        "android.window.TransitionInfo": TransitionInfo.self,
        "android.view.SurfaceControl.Transaction": SurfaceControl.Transaction.self,
        "android.view.InputChannel": InputChannel.self,
        "android.view.InputEvent": InputEvent.self,
        "android.view.MotionEvent": MotionEvent.self,
        "android.view.VerifiedInputEvent": VerifiedInputEvent.self,
        "android.view.InputMonitor": InputMonitor.self,
        "com.android.internal.inputmethod.InputBindResult": InputBindResult.self,
        "android.window.InputTransferToken": InputTransferToken.self,
        "android.view.WindowManager.LayoutParams": WindowManager.LayoutParams.self,
        "android.view.Surface": Surface.self,
        "android.view.SurfaceControl": SurfaceControl.self,
        "android.view.SurfaceControlViewHost.SurfacePackage": SurfaceControlViewHost.SurfacePackage.self,
        "android.window.DisplayAreaInfo": DisplayAreaInfo.self,
        "android.view.InsetsState": InsetsState.self,
        "android.view.InsetsSourceControl": InsetsSourceControl.self,
        "android.view.InsetsSourceControl.Array": InsetsSourceControl.Array.self,
        "android.view.DisplayShape": DisplayShape.self,
        "android.view.RoundedCorners": RoundedCorners.self,
        "android.widget.RemoteViews": RemoteViews.self,
        "android.widget.RemoteViews.RemoteCollectionItems": RemoteViews.RemoteCollectionItems.self,
        "android.service.notification.NotificationStats": NotificationStats.self,
        "android.app.Notification": Notification.self,
        "android.app.Notification.Action": Notification.Action.self,
        "android.app.RemoteInput": RemoteInput.self,
        "android.service.notification.StatusBarNotification": StatusBarNotification.self,
        "android.service.notification.SnoozeCriterion": SnoozeCriterion.self,
        "android.service.notification.NotificationRankingUpdate": NotificationRankingUpdate.self,
        "android.view.inputmethod.InputMethodInfo": InputMethodInfo.self,
        "com.android.internal.inputmethod.InputMethodInfoSafeList": InputMethodInfoSafeList.self,
        "android.net.wifi.OuiKeyedData": OuiKeyedData.self,
        "android.net.wifi.rtt.RangingResult": RangingResult.self,
        "android.net.wifi.rtt.ResponderLocation": ResponderLocation.self,
        "android.net.wifi.rtt.CivicLocation": CivicLocation.self,
        "android.content.pm.SigningDetails": SigningDetails.self,
        "android.companion.AssociationRequest": AssociationRequest.self,
        "android.companion.BluetoothDeviceFilter": BluetoothDeviceFilter.self,
        "android.companion.BluetoothLeDeviceFilter": BluetoothLeDeviceFilter.self,
        "android.companion.WifiDeviceFilter": WifiDeviceFilter.self,
        "android.hardware.biometrics.PromptInfo": PromptInfo.self,
        "android.bluetooth.le.ScanFilter": BluetoothLeScanFilter.self,
        "android.bluetooth.le.TransportBlockFilter": TransportBlockFilter.self,
        "com.android.ims.internal.uce.common.UceLong": UceLong.self,
        "com.android.ims.internal.uce.common.CapInfo": CapInfo.self,
        "com.android.ims.internal.uce.options.OptionsCapInfo": OptionsCapInfo.self,
        "com.android.ims.internal.uce.options.OptionsCmdId": OptionsCmdId.self,
        "com.android.ims.internal.uce.options.OptionsCmdStatus": OptionsCmdStatus.self,
        "com.android.ims.internal.uce.options.OptionsSipResponse": OptionsSipResponse.self,
        "com.android.ims.internal.uce.presence.PresCapInfo": PresCapInfo.self,
        "com.android.ims.internal.uce.presence.PresCmdId": PresCmdId.self,
        "com.android.ims.internal.uce.presence.PresCmdStatus": PresCmdStatus.self,
        "com.android.ims.internal.uce.presence.PresPublishTriggerType": PresPublishTriggerType.self,
        "com.android.ims.internal.uce.presence.PresResInfo": PresResInfo.self,
        "com.android.ims.internal.uce.presence.PresResInstanceInfo": PresResInstanceInfo.self,
        "com.android.ims.internal.uce.presence.PresRlmiInfo": PresRlmiInfo.self,
        "com.android.ims.internal.uce.presence.PresServiceInfo": PresServiceInfo.self,
        "com.android.ims.internal.uce.presence.PresSipResponse": PresSipResponse.self,
        "com.android.ims.internal.uce.presence.PresSubscriptionState": PresSubscriptionState.self,
        "com.android.ims.internal.uce.presence.PresTupleInfo": PresTupleInfo.self,
        "android.os.health.HealthStatsParceler": HealthStatsParceler.self,
        "android.os.health.TimerStat": TimerStat.self,
        "android.os.DropBoxManager.Entry": DropBoxManager.Entry.self,
        "android.content.pm.PackageInstaller.InstallConstraints": PackageInstaller.InstallConstraints.self,
        "android.net.wifi.WifiScanner.ScanData": WifiScanner.ScanData.self,
        "android.hardware.soundtrigger.SoundTrigger.ConfidenceLevel": SoundTrigger.ConfidenceLevel.self,
        "android.hardware.soundtrigger.SoundTrigger.Keyphrase": SoundTrigger.Keyphrase.self,
        "android.hardware.soundtrigger.SoundTrigger.RecognitionEvent": SoundTrigger.RecognitionEvent.self,
        "android.hardware.soundtrigger.SoundTrigger.KeyphraseRecognitionEvent": SoundTrigger.KeyphraseRecognitionEvent.self,
        "android.hardware.soundtrigger.SoundTrigger.GenericRecognitionEvent": SoundTrigger.GenericRecognitionEvent.self,
        "android.hardware.soundtrigger.SoundTrigger.KeyphraseRecognitionExtra": SoundTrigger.KeyphraseRecognitionExtra.self,
        "android.hardware.soundtrigger.SoundTrigger.KeyphraseSoundModel": SoundTrigger.KeyphraseSoundModel.self,
        "android.hardware.soundtrigger.SoundTrigger.ModelParamRange": SoundTrigger.ModelParamRange.self,
        "android.hardware.soundtrigger.SoundTrigger.ModuleProperties": SoundTrigger.ModuleProperties.self,
        "android.hardware.soundtrigger.SoundTrigger.RecognitionConfig": SoundTrigger.RecognitionConfig.self,
        "android.media.AudioFormat": AudioFormat.self,
        "android.media.AudioTimestamp": AudioTimestamp.self,
        "android.media.MediaSyncEvent": MediaSyncEvent.self,
        "android.service.voice.HotwordAudioStream": HotwordAudioStream.self,
        "android.service.voice.HotwordDetectedResult": HotwordDetectedResult.self,
        "android.service.voice.SoundTriggerFailure": SoundTriggerFailure.self,
        "android.net.IpPrefix": IpPrefix.self,
        "android.net.RouteInfo": RouteInfo.self,
        "android.net.NetworkTemplate": NetworkTemplate.self,
        "android.net.NetworkPolicy": NetworkPolicy.self,
        "com.android.internal.net.VpnConfig": VpnConfig.self,
        "com.android.internal.net.VpnProfile": VpnProfile.self,
        "android.app.SearchableInfo": SearchableInfo.self,
        "android.appwidget.AppWidgetProviderInfo": AppWidgetProviderInfo.self,
        "android.app.LocaleConfig": LocaleConfig.self,
        "android.app.prediction.AppTarget": AppTarget.self,
        "android.app.prediction.AppTargetId": AppTargetId.self,
        "android.app.prediction.AppTargetEvent": AppTargetEvent.self,
        "android.app.contentsuggestions.ContentSelection": ContentSelection.self,
        "android.app.contentsuggestions.ClassificationsRequest": ClassificationsRequest.self,
        "android.app.people.ConversationChannel": ConversationChannel.self,
        "android.app.people.ConversationStatus": ConversationStatus.self,
        "android.app.timedetector.ManualTimeSuggestion": ManualTimeSuggestion.self,
        "android.app.wallpapereffectsgeneration.CameraAttributes": CameraAttributes.self,
        "android.app.wallpapereffectsgeneration.CinematicEffectRequest": CinematicEffectRequest.self,
        "android.app.wallpapereffectsgeneration.CinematicEffectResponse": CinematicEffectResponse.self,
        "android.app.wallpapereffectsgeneration.TexturedMesh": TexturedMesh.self,
        "android.bluetooth.le.PeriodicAdvertisingParameters": PeriodicAdvertisingParameters.self,
        "android.companion.virtual.ActivityPolicyExemption": ActivityPolicyExemption.self,
        "android.companion.virtual.VirtualDevice": VirtualDevice.self,
        "android.content.SyncStatusInfo": SyncStatusInfo.self,
        "android.credentials.Credential": Credential.self,
        "android.credentials.CredentialProviderInfo": CredentialProviderInfo.self,
        "android.credentials.GetCredentialResponse": GetCredentialResponse.self,
        "android.hardware.location.GeofenceHardwareRequestParcelable": GeofenceHardwareRequestParcelable.self,
        "android.hardware.radio.ProgramSelector": ProgramSelector.self,
        "android.net.RssiCurve": RssiCurve.self,
        "android.net.ScoredNetwork": ScoredNetwork.self,
        "android.os.Messenger": Messenger.self,
        "android.os.ParcelableException": ParcelableException.self,
        "android.os.connectivity.WifiActivityEnergyInfo": WifiActivityEnergyInfo.self,
        "android.printservice.recommendation.RecommendationInfo": RecommendationInfo.self,
        "android.service.quicksettings.Tile": Tile.self,
        "android.view.textservice.SpellCheckerInfo": SpellCheckerInfo.self,
        "android.view.textservice.SpellCheckerSubtype": SpellCheckerSubtype.self,
        "com.android.internal.logging.InstanceId": InstanceId.self,
        "android.bluetooth.le.AdvertisingSetParameters": AdvertisingSetParameters.self,
        "android.bluetooth.le.ScanSettings": BluetoothLeScanSettings.self,
        "android.bluetooth.BluetoothActivityEnergyInfo": BluetoothActivityEnergyInfo.self,
        "android.bluetooth.BluetoothAvrcpPlayerSettings": BluetoothAvrcpPlayerSettings.self,
        "android.bluetooth.BluetoothLeAudioCodecConfig": BluetoothLeAudioCodecConfig.self,
        "android.bluetooth.BluetoothLeAudioCodecStatus": BluetoothLeAudioCodecStatus.self,
        "android.bluetooth.BluetoothLeBroadcastReceiveState": BluetoothLeBroadcastReceiveState.self,
        "android.bluetooth.BluetoothLeBroadcastSettings": BluetoothLeBroadcastSettings.self,
        "android.bluetooth.BluetoothLeCall": BluetoothLeCall.self,
        "android.net.wifi.CoexUnsafeChannel": CoexUnsafeChannel.self,
        "android.net.wifi.WifiNetworkSelectionConfig": WifiNetworkSelectionConfig.self,
        "android.net.wifi.aware.AwarePairingConfig": AwarePairingConfig.self,
        "android.net.wifi.aware.PublishConfig": PublishConfig.self,
        "android.net.wifi.aware.SubscribeConfig": SubscribeConfig.self,
        "android.app.GameState": GameState.self,
        "android.app.RemoteLockscreenValidationResult": RemoteLockscreenValidationResult.self,
        "android.app.prediction.AppPredictionContext": AppPredictionContext.self,
        "android.app.search.SearchContext": SearchContext.self,
        "android.app.search.SearchTargetEvent": SearchTargetEvent.self,
        "android.app.smartspace.SmartspaceConfig": SmartspaceConfig.self,
        "android.app.contentsuggestions.SelectionsRequest": SelectionsRequest.self,
        "android.hardware.input.VirtualKeyEvent": VirtualKeyEvent.self,
        "android.service.quickaccesswallet.WalletServiceEventListenerRequest": WalletServiceEventListenerRequest.self,
        "android.service.voice.HotwordDetectionServiceFailure": HotwordDetectionServiceFailure.self,
        "android.service.voice.VisualQueryDetectionServiceFailure": VisualQueryDetectionServiceFailure.self,
        "android.service.voice.VisualQueryAttentionResult": VisualQueryAttentionResult.self,
        "android.service.voice.VisualQueryDetectedResult": VisualQueryDetectedResult.self,
        "android.hardware.biometrics.BiometricSourceType": BiometricSourceType.self,
        "android.hardware.location.ContextHubMessage": ContextHubMessage.self,
        "android.hardware.contexthub.HubMessage": HubMessage.self,
        "android.net.NetworkKey": NetworkKey.self,
        "android.net.NetworkScorerAppData": NetworkScorerAppData.self,
        "android.view.contentcapture.DataShareRequest": DataShareRequest.self,
        "android.view.contentcapture.DataRemovalRequest": DataRemovalRequest.self,
        "android.content.pm.InstantAppRequestInfo": InstantAppRequestInfo.self,
        "android.service.notification.NotificationListenerFilter": NotificationListenerFilter.self,
        "android.companion.ObservingDevicePresenceRequest": ObservingDevicePresenceRequest.self,
        "android.net.InterfaceConfiguration": InterfaceConfiguration.self,
        "android.app.slice.SliceSpec": SliceSpec.self,
        "android.app.time.UnixEpochTime": UnixEpochTime.self,
        "android.app.timezonedetector.ManualTimeZoneSuggestion": ManualTimeZoneSuggestion.self,
        "android.content.SyncAdapterType": SyncAdapterType.self,
        "android.content.SyncInfo": SyncInfo.self,
        "android.content.pm.ModuleInfo": ModuleInfo.self,
        "android.hardware.input.InputDeviceIdentifier": InputDeviceIdentifier.self,
        "android.hardware.input.TouchCalibration": TouchCalibration.self,
        "android.hardware.lights.Light": Light.self,
        "android.os.CoolingDevice": CoolingDevice.self,
        "android.os.ParcelDuration": ParcelDuration.self,
        "android.os.storage.DiskInfo": DiskInfo.self,
        "android.view.textservice.TextInfo": TextInfo.self,
        "android.view.inputmethod.CompletionInfo": CompletionInfo.self,
        "android.view.inputmethod.CursorAnchorInfo": CursorAnchorInfo.self,
        "android.net.wifi.WifiScanner.ScanSettings": WifiScanner.ScanSettings.self,
        "android.app.AutomaticZenRule": AutomaticZenRule.self,
        "android.app.NotificationManager.Policy": NotificationManager.Policy.self,
        "android.credentials.GetCredentialRequest": GetCredentialRequest.self,
        "android.bluetooth.le.AdvertiseData": AdvertiseData.self,
        "android.bluetooth.BluetoothGattService": BluetoothGattService.self,
        "android.os.BatterySaverPolicyConfig": BatterySaverPolicyConfig.self,
        "android.hardware.location.ContextHubInfo": ContextHubInfo.self,
        "android.hardware.devicestate.DeviceStateInfo": DeviceStateInfo.self,
        "android.content.ContentCaptureOptions": ContentCaptureOptions.self,
        "android.hardware.face.FaceAuthenticateOptions": FaceAuthenticateOptions.self,
        "android.bluetooth.BluetoothHeadsetClientCall": BluetoothHeadsetClientCall.self,
        "android.webkit.WebViewProviderInfo": WebViewProviderInfo.self,
        "android.service.settings.suggestions.Suggestion": Suggestion.self,
        "android.service.notification.Adjustment": Adjustment.self,
        "android.app.WallpaperInfo": WallpaperInfo.self,
        "android.content.om.OverlayInfo": OverlayInfo.self,
        "android.content.SyncRequest": SyncRequest.self,
        "android.hardware.fingerprint.Fingerprint": Fingerprint.self,
        "android.os.Temperature": Temperature.self,
        "android.service.resolver.ResolverTarget": ResolverTarget.self,
        "android.service.voice.HotwordRejectedResult": HotwordRejectedResult.self,
        "android.hardware.face.FaceSensorPropertiesInternal": FaceSensorPropertiesInternal.self,
        "android.hardware.location.NanoAppMessage": NanoAppMessage.self,
        "android.hardware.input.KeyboardLayout": KeyboardLayout.self,
        "android.app.usage.StorageStats": StorageStats.self,
        "android.service.notification.Condition": Condition.self,
        "com.android.internal.widget.LockscreenCredential": LockscreenCredential.self,
        "android.net.wifi.p2p.WifiP2pGroup": WifiP2pGroup.self,
        "android.net.wifi.p2p.WifiP2pDevice": WifiP2pDevice.self,
        "android.net.wifi.p2p.WifiP2pInfo": WifiP2pInfo.self,
        "android.os.SharedMemory": SharedMemory.self,
        "android.telephony.SubscriptionPlan": SubscriptionPlan.self,
        "android.view.KeyEvent": KeyEvent.self,
        "com.android.internal.widget.VerifyCredentialResponse": VerifyCredentialResponse.self,
        "android.hardware.face.Face": Face.self,
        "android.hardware.lights.LightState": LightState.self,
        "android.hardware.radio.RadioManager.BandConfig": RadioManager.BandConfig.self,
        "android.net.Network": Network.self,
        "android.hardware.soundtrigger.SoundTrigger.GenericSoundModel": SoundTrigger.GenericSoundModel.self,
        "android.hardware.display.Time": Time.self,
        "android.hardware.biometrics.SensorPropertiesInternal": SensorPropertiesInternal.self,
        "android.hardware.biometrics.ComponentInfoInternal": ComponentInfoInternal.self,
        "android.app.VoiceInteractor.Prompt": VoiceInteractor.Prompt.self,
        "android.app.VoiceInteractor.PickOptionRequest.Option": VoiceInteractor.PickOptionRequest.Option.self,
        "android.content.ClipData": ClipData.self,
        "android.content.ClipDescription": ClipDescription.self,
        "android.view.textclassifier.TextLinks": TextLinks.self,
        "android.app.usage.UsageEvents": UsageEvents.self,
        "android.app.usage.UsageEventsQuery": UsageEventsQuery.self,
        "android.content.pm.ShortcutInfo": ShortcutInfo.self,
        "android.app.Person": Person.self,
        "android.companion.AssociationInfo": AssociationInfo.self,
        "android.companion.AssociatedDevice": AssociatedDevice.self,
        "android.companion.DeviceId": DeviceId.self,
        "android.bluetooth.BluetoothLeBroadcastMetadata": BluetoothLeBroadcastMetadata.self,
        "android.bluetooth.BluetoothLeBroadcastSubgroup": BluetoothLeBroadcastSubgroup.self,
        "android.bluetooth.BluetoothLeBroadcastChannel": BluetoothLeBroadcastChannel.self,
        "android.bluetooth.BluetoothLeAudioCodecConfigMetadata": BluetoothLeAudioCodecConfigMetadata.self,
        "android.bluetooth.BluetoothLeAudioContentMetadata": BluetoothLeAudioContentMetadata.self,
        "android.window.WindowContainerTransaction": WindowContainerTransaction.self,
        "android.graphics.Insets": Insets.self,
        "android.window.KeyguardState": KeyguardState.self,
        "android.window.TaskFragmentAnimationParams": TaskFragmentAnimationParams.self,
        "android.window.TaskFragmentOrganizerToken": TaskFragmentOrganizerToken.self,
        "android.window.TaskFragmentCreationParams": TaskFragmentCreationParams.self,
        "android.window.TaskFragmentOperation": TaskFragmentOperation.self,
        "android.view.InsetsFrameProvider": InsetsFrameProvider.self,
        "android.net.LinkAddress": LinkAddress.self,
        "android.net.ProxyInfo": ProxyInfo.self,
        "android.net.StaticIpConfiguration": StaticIpConfiguration.self,
        "android.net.IpConfiguration": IpConfiguration.self,
        "android.net.wifi.SecurityParams": SecurityParams.self,
        "android.net.wifi.WifiEnterpriseConfig": WifiEnterpriseConfig.self,
        "android.net.wifi.WifiConfiguration": WifiConfiguration.self,
        "android.net.wifi.SoftApConfiguration": SoftApConfiguration.self,
        "android.net.MacAddress": MacAddress.self,
        "android.bluetooth.le.ScanResult": BluetoothLeScanResult.self,
        "android.net.wifi.ScanResult": WifiScanResult.self,
        "android.content.pm.KeySet": KeySet.self,
        "android.app.search.Query": Query.self,
        "android.bluetooth.BluetoothHapPresetInfo": BluetoothHapPresetInfo.self,
        "android.hardware.contexthub.HubEndpointInfo": HubEndpointInfo.self,
        "android.hardware.contexthub.HubServiceInfo": HubServiceInfo.self,
        "android.app.ambientcontext.AmbientContextEventRequest": AmbientContextEventRequest.self,
        "android.content.pm.verify.domain.DomainSet": DomainSet.self,
        "android.app.NotificationChannelGroup": NotificationChannelGroup.self,
        "android.view.MagnificationSpec": MagnificationSpec.self,
        "android.flags.SyncableFlag": SyncableFlag.self,
        "android.view.inputmethod.TextAttribute": TextAttribute.self,
        "android.view.autofill.AutofillValue": AutofillValue.self,
        "android.app.WallpaperColors": WallpaperColors.self,
        "android.hardware.hdmi.HdmiDeviceInfo": HdmiDeviceInfo.self,
        "android.view.inputmethod.InputMethodSubtype": InputMethodSubtype.self,
        "android.graphics.Region": Region.self,
        "android.graphics.RectF": RectF.self,
        "android.content.pm.VersionedPackage": VersionedPackage.self,
        "android.view.textclassifier.TextClassificationSessionId": TextClassificationSessionId.self,
        "android.net.wifi.WifiSsid": WifiSsid.self,
        "android.graphics.Bitmap": Bitmap.self,
        "android.graphics.Gainmap": Gainmap.self,
        "android.app.ActivityManager.RunningTaskInfo": ActivityManager.RunningTaskInfo.self,
        "android.app.ActivityManager.TaskDescription": ActivityManager.TaskDescription.self,
        "android.app.AppCompatTaskInfo": AppCompatTaskInfo.self,
        "android.app.CameraCompatTaskInfo": CameraCompatTaskInfo.self,
        "android.content.res.ColorStateList": ColorStateList.self,
        "android.content.res.Configuration": Configuration.self,
        "android.graphics.drawable.Icon": Icon.self,
        "android.os.LocaleList": LocaleList.self,
        "android.content.LocusId": LocusId.self,
        "android.app.PictureInPictureParams": PictureInPictureParams.self,
        "android.graphics.Point": Point.self,
        "android.app.RemoteAction": RemoteAction.self,
        "android.app.WindowConfiguration": WindowConfiguration.self,
        "android.window.WindowContainerToken": WindowContainerToken.self,
        "android.hardware.usb.UsbDevice": UsbDevice.self,
        "android.hardware.usb.UsbConfiguration": UsbConfiguration.self,
        "android.hardware.usb.UsbInterface": UsbInterface.self,
        "android.hardware.usb.UsbEndpoint": UsbEndpoint.self,
        "android.app.NotificationChannel": NotificationChannel.self,
        "android.media.AudioAttributes": AudioAttributes.self,
        "android.os.VibrationEffect": VibrationEffect.self,
        "android.os.ResultReceiver": ResultReceiver.self,
        "android.print.PrintJobInfo": PrintJobInfo.self,
        "android.print.PrintAttributes": PrintAttributes.self,
        "android.print.PageRange": PageRange.self,
        "android.print.PrintDocumentInfo": PrintDocumentInfo.self,
        "android.app.search.SearchSessionId": SearchSessionId.self,
        "android.app.smartspace.SmartspaceSessionId": SmartspaceSessionId.self,
        "android.hardware.usb.UsbAccessory": UsbAccessory.self,
        "android.content.pm.UserInfo": UserInfo.self,
        "android.content.pm.PackageInfo": PackageInfo.self,
        "android.content.pm.PermissionInfo": PermissionInfo.self,
        "android.content.pm.InstrumentationInfo": InstrumentationInfo.self,
        "android.content.pm.FeatureInfo": FeatureInfo.self,
        "android.content.pm.FeatureGroupInfo": FeatureGroupInfo.self,
        "android.content.pm.ConfigurationInfo": ConfigurationInfo.self,
        "android.content.pm.Signature": Signature.self,
        "android.content.pm.SigningInfo": SigningInfo.self,
        "android.content.pm.Attribution": Attribution.self,
        "android.os.ParcelUuid": ParcelUuid.self,
        "android.os.UserHandle": UserHandle.self,
    ]
    #expect(Set(implemented.keys) == AIDLFrameworkParcelables.qualifiedNames)
    for (qualifiedName, type) in implemented {
        if let swiftName = AIDLFrameworkParcelables.swiftNames[qualifiedName] {
            #expect(swiftName == String(describing: type))
        } else {
            #expect(qualifiedName.hasSuffix("." + String(describing: type)))
        }
    }
    #expect(Set(AIDLFrameworkParcelables.swiftNames.keys).isSubset(of: AIDLFrameworkParcelables.qualifiedNames))
    #expect(AIDLFrameworkParcelables.module == "AndroidFramework")
}

// MARK: - Generated bindings

@Test func generatedBindingsUseFrameworkParcelables() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    defer { try? FileManager.default.removeItem(at: root) }
    for (path, source) in [
        ("android/bluetooth/BluetoothDevice.aidl", "package android.bluetooth; parcelable BluetoothDevice;"),
        ("android/content/ComponentName.aidl", "package android.content; parcelable ComponentName;"),
        ("demo/IDeviceManager.aidl", """
            package demo;
            import android.bluetooth.BluetoothDevice;
            import android.content.ComponentName;
            interface IDeviceManager {
                boolean connect(in BluetoothDevice device);
                @nullable ComponentName owner(in BluetoothDevice device);
                List<BluetoothDevice> bonded();
            }

            """),
    ] {
        let file = root.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try source.write(to: file, atomically: true, encoding: .utf8)
    }
    let source = root.appendingPathComponent("demo/IDeviceManager.aidl").path
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("GeneratedDeviceManager.swift")
    #expect(try AIDLCompiler().compile(sourcePath: source, includePaths: [root.path], frameworkParcelables: true)
        == String(contentsOf: fixture, encoding: .utf8))
    #expect(throws: AIDLSwiftGenerationError.self) {
        try AIDLCompiler().compile(sourcePath: source, includePaths: [root.path])
    }

    let service = DeviceManagerService()
    let proxy = IDeviceManagerProxy(remote: service)
    let headset = BluetoothDevice(address: "00:11:22:AA:BB:CC")
    #expect(try await proxy.connect(headset))
    #expect(try await proxy.owner(headset) == ComponentName(packageName: "com.example", className: "com.example.Headset"))
    #expect(try await proxy.owner(BluetoothDevice(address: "FF:FF:FF:FF:FF:FF")) == nil)
    #expect(try await proxy.bonded() == [headset])

    // The device travels as a typed object: presence marker, then its fields.
    var request = Parcel()
    request.appendInterfaceToken(IDeviceManagerProxy.descriptor)
    request.append(Int32(1))
    try headset.write(to: &request)
    let reply = try await service.transact(code: IDeviceManagerTransactionCode.connect, data: request, flags: [])
    var reader = reply.reader()
    try reader.readException()
    #expect(try reader.readBool())
}

private final class DeviceManagerService: IDeviceManagerStub, @unchecked Sendable {
    let connected = Mutex<[BluetoothDevice]>([])

    override func connect(_ device: BluetoothDevice) async throws -> Bool {
        connected.withLock { $0.append(device) }
        return true
    }

    override func owner(_ device: BluetoothDevice) async throws -> ComponentName? {
        connected.withLock { $0.contains(device) }
            ? ComponentName(packageName: "com.example", className: "com.example.Headset") : nil
    }

    override func bonded() async throws -> [BluetoothDevice] {
        connected.withLock { $0 }
    }
}
