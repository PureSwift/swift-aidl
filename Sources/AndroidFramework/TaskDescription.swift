import Binder

/// `android.app.ActivityManager`, as a namespace for its nested parcelables.
public enum ActivityManager {}

extension ActivityManager {

    /// `ActivityManager.TaskDescription`: how a task appears in recents: its
    /// label, icon and colors.
    ///
    /// Matches `TaskDescription.writeToParcel` for ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 12 | ``colorBackgroundFloating`` added at the end |
    /// | 15 | ``systemBarsAppearance`` and ``topOpaqueSystemBarsAppearance`` added after ``navigationBarColor`` |
    ///
    /// A bitmap icon cannot be read; see ``Icon``.
    public struct TaskDescription: BinderParcelable, Equatable, Sendable {

        public var label: String?
        public var icon: Icon?
        public var colorPrimary: Int32 = 0
        public var colorBackground: Int32 = 0
        public var statusBarColor: Int32 = 0
        public var navigationBarColor: Int32 = 0

        /// Android 15 and later.
        public var systemBarsAppearance: Int32 = 0

        /// Android 15 and later.
        public var topOpaqueSystemBarsAppearance: Int32 = 0

        public var ensureStatusBarContrastWhenTransparent = false
        public var ensureNavigationBarContrastWhenTransparent = false

        /// `ActivityInfo.RESIZE_MODE_*`.
        public var resizeMode: Int32 = 0

        public var minWidth: Int32 = -1
        public var minHeight: Int32 = -1

        /// The file the system saved the icon to.
        public var iconFilename: String?

        /// Android 12 and later.
        public var colorBackgroundFloating: Int32 = 0

        public init(label: String? = nil, icon: Icon? = nil) {
            self.label = label
            self.icon = icon
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init(
                label: try reader.readInt32() != 0 ? try reader.readString() : nil,
                icon: try reader.readPresent(Icon.self)
            )
            colorPrimary = try reader.readInt32()
            colorBackground = try reader.readInt32()
            statusBarColor = try reader.readInt32()
            navigationBarColor = try reader.readInt32()
            if release >= .android15 {
                systemBarsAppearance = try reader.readInt32()
                topOpaqueSystemBarsAppearance = try reader.readInt32()
            }
            ensureStatusBarContrastWhenTransparent = try reader.readBool()
            ensureNavigationBarContrastWhenTransparent = try reader.readBool()
            resizeMode = try reader.readInt32()
            minWidth = try reader.readInt32()
            minHeight = try reader.readInt32()
            iconFilename = try reader.readInt32() != 0 ? try reader.readString() : nil
            if release >= .android12 { colorBackgroundFloating = try reader.readInt32() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            Self.appendMarkedString(label, to: &parcel)
            try parcel.appendPresent(icon)
            parcel.append(colorPrimary)
            parcel.append(colorBackground)
            parcel.append(statusBarColor)
            parcel.append(navigationBarColor)
            if release >= .android15 {
                parcel.append(systemBarsAppearance)
                parcel.append(topOpaqueSystemBarsAppearance)
            }
            parcel.append(ensureStatusBarContrastWhenTransparent)
            parcel.append(ensureNavigationBarContrastWhenTransparent)
            parcel.append(resizeMode)
            parcel.append(minWidth)
            parcel.append(minHeight)
            Self.appendMarkedString(iconFilename, to: &parcel)
            if release >= .android12 { parcel.append(colorBackgroundFloating) }
        }

        private static func appendMarkedString(_ string: String?, to parcel: inout Parcel) {
            if let string {
                parcel.append(Int32(1))
                parcel.append(string)
            } else {
                parcel.append(Int32(0))
            }
        }
    }
}
