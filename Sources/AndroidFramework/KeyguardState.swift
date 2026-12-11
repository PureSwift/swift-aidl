import Binder

/// `android.window.KeyguardState`: whether the keyguard and the always-on
/// display are showing. Android 16 added it.
///
/// Matches `KeyguardState.writeToParcel`: the two flags.
public struct KeyguardState: BinderParcelable, Hashable, Sendable {

    public var isKeyguardShowing: Bool
    public var isAodShowing: Bool

    public init(isKeyguardShowing: Bool, isAodShowing: Bool) {
        self.isKeyguardShowing = isKeyguardShowing
        self.isAodShowing = isAodShowing
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(isKeyguardShowing: try reader.readBool(), isAodShowing: try reader.readBool())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isKeyguardShowing)
        parcel.append(isAodShowing)
    }
}
