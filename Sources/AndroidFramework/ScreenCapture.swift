import Binder

/// A namespace for types nested in `android.window.ScreenCapture`.
public enum ScreenCapture {}

extension ScreenCapture {

    /// `ScreenCapture.ScreenCaptureListener`: what to give a screenshot to.
    ///
    /// Matches `ScreenCaptureListener.writeToParcel`, unchanged from Android 14,
    /// which added it, through 16. Whether there is one, then its binder.
    public struct ScreenCaptureListener: BinderParcelable, Equatable, Sendable {

        /// The native `gui::IScreenCaptureListener`.
        @SameBinder public var listener: (any IBinder)? = nil

        public init(listener: (any IBinder)?) {
            self.listener = listener
        }

        public init(from reader: inout Parcel.Reader) throws {
            listener = try reader.readBool() ? try reader.readStrongBinder() : nil
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(listener != nil)
            if let listener { parcel.appendStrongBinder(listener) }
        }
    }
}
