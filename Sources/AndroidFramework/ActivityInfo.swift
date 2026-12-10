import Binder

/// `android.content.pm.ActivityInfo`: an activity or broadcast receiver
/// declared in a manifest.
///
/// Matches `ActivityInfo.writeToParcel` for ``AndroidRelease/current``: the
/// embedding certificates are written from Android 13, the display category
/// from Android 14 and the content URI permission from Android 15.
public struct ActivityInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other components.
    public var component: ComponentInfo

    public var theme: Int32 = 0

    /// `LAUNCH_*`.
    public var launchMode: Int32 = 0

    /// `DOCUMENT_LAUNCH_*`.
    public var documentLaunchMode: Int32 = 0

    public var permission: String?
    public var taskAffinity: String?
    public var targetActivity: String?
    public var launchToken: String?

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    /// `PRIVATE_FLAG_*` bits.
    public var privateFlags: Int32 = 0

    /// `SCREEN_ORIENTATION_*`.
    public var screenOrientation: Int32 = -1

    /// `CONFIG_*` bits.
    public var configChanges: Int32 = 0

    /// `WindowManager.LayoutParams.SOFT_INPUT_*`.
    public var softInputMode: Int32 = 0

    public var uiOptions: Int32 = 0
    public var parentActivityName: String?

    /// `PERSIST_*`.
    public var persistableMode: Int32 = 0

    public var maxRecents: Int32 = 0

    /// `LOCK_TASK_LAUNCH_MODE_*`.
    public var lockTaskLaunchMode: Int32 = 0

    /// The `<layout>` element, when declared.
    public var windowLayout: WindowLayout?

    /// `RESIZE_MODE_*`.
    public var resizeMode: Int32 = 2

    public var requestedVrComponent: String?
    public var rotationAnimation: Int32 = -1

    /// `COLOR_MODE_*`.
    public var colorMode: Int32 = 0

    public var maxAspectRatio: Float = 0
    public var minAspectRatio: Float = 0
    public var supportsSizeChanges = false

    /// Signing certificate digests allowed to embed the activity.
    public var knownActivityEmbeddingCerts: [String?]?

    public var requiredDisplayCategory: String?

    /// `CONTENT_URI_PERMISSION_*`.
    public var requireContentUriPermissionFromCaller: Int32 = 0

    public init(_ component: ComponentInfo = ComponentInfo()) {
        self.component = component
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(try ComponentInfo(from: &reader))
        theme = try reader.readInt32()
        launchMode = try reader.readInt32()
        documentLaunchMode = try reader.readInt32()
        permission = try reader.readString8()
        taskAffinity = try reader.readString8()
        targetActivity = try reader.readString8()
        launchToken = try reader.readString8()
        flags = try reader.readInt32()
        privateFlags = try reader.readInt32()
        screenOrientation = try reader.readInt32()
        configChanges = try reader.readInt32()
        softInputMode = try reader.readInt32()
        uiOptions = try reader.readInt32()
        parentActivityName = try reader.readString8()
        persistableMode = try reader.readInt32()
        maxRecents = try reader.readInt32()
        lockTaskLaunchMode = try reader.readInt32()
        windowLayout = try reader.readPresent(WindowLayout.self)
        resizeMode = try reader.readInt32()
        requestedVrComponent = try reader.readString8()
        rotationAnimation = try reader.readInt32()
        colorMode = try reader.readInt32()
        maxAspectRatio = try reader.readFloat()
        minAspectRatio = try reader.readFloat()
        supportsSizeChanges = try reader.readBool()
        if release >= .android13 { knownActivityEmbeddingCerts = try reader.readStringArray() }
        if release >= .android14 { requiredDisplayCategory = try reader.readString8() }
        if release >= .android15 { requireContentUriPermissionFromCaller = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try component.write(to: &parcel)
        parcel.append(theme)
        parcel.append(launchMode)
        parcel.append(documentLaunchMode)
        parcel.appendString8(permission)
        parcel.appendString8(taskAffinity)
        parcel.appendString8(targetActivity)
        parcel.appendString8(launchToken)
        parcel.append(flags)
        parcel.append(privateFlags)
        parcel.append(screenOrientation)
        parcel.append(configChanges)
        parcel.append(softInputMode)
        parcel.append(uiOptions)
        parcel.appendString8(parentActivityName)
        parcel.append(persistableMode)
        parcel.append(maxRecents)
        parcel.append(lockTaskLaunchMode)
        try parcel.appendPresent(windowLayout)
        parcel.append(resizeMode)
        parcel.appendString8(requestedVrComponent)
        parcel.append(rotationAnimation)
        parcel.append(colorMode)
        parcel.appendFloat(maxAspectRatio)
        parcel.appendFloat(minAspectRatio)
        parcel.append(supportsSizeChanges)
        if release >= .android13 { parcel.appendStringArray(knownActivityEmbeddingCerts) }
        if release >= .android14 { parcel.appendString8(requiredDisplayCategory) }
        if release >= .android15 { parcel.append(requireContentUriPermissionFromCaller) }
    }
}

public extension ActivityInfo {

    /// `ActivityInfo.WindowLayout`: the `<layout>` element's size and
    /// placement for a freeform window.
    struct WindowLayout: BinderParcelable, Equatable, Sendable {
        public var width: Int32
        public var widthFraction: Float
        public var height: Int32
        public var heightFraction: Float
        public var gravity: Int32
        public var minWidth: Int32
        public var minHeight: Int32
        public var windowLayoutAffinity: String?

        public init(
            width: Int32 = -1, widthFraction: Float = -1, height: Int32 = -1, heightFraction: Float = -1,
            gravity: Int32 = 0, minWidth: Int32 = -1, minHeight: Int32 = -1, windowLayoutAffinity: String? = nil
        ) {
            self.width = width
            self.widthFraction = widthFraction
            self.height = height
            self.heightFraction = heightFraction
            self.gravity = gravity
            self.minWidth = minWidth
            self.minHeight = minHeight
            self.windowLayoutAffinity = windowLayoutAffinity
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                width: try reader.readInt32(), widthFraction: try reader.readFloat(),
                height: try reader.readInt32(), heightFraction: try reader.readFloat(),
                gravity: try reader.readInt32(), minWidth: try reader.readInt32(), minHeight: try reader.readInt32(),
                windowLayoutAffinity: try reader.readString8()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(width)
            parcel.appendFloat(widthFraction)
            parcel.append(height)
            parcel.appendFloat(heightFraction)
            parcel.append(gravity)
            parcel.append(minWidth)
            parcel.append(minHeight)
            parcel.appendString8(windowLayoutAffinity)
        }
    }
}
