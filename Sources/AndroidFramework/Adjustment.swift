import Binder

/// `android.service.notification.Adjustment`: changes a notification
/// assistant asks the system to make to a notification.
///
/// Matches `Adjustment.writeToParcel`, unchanged from Android 11 through 16:
/// the package, the notification key and the explanation, each as `1`
/// followed by a string (a `CharSequence` for the explanation, plain text
/// only) or `0` for none; the signals as a ``Bundle``; the user id as an
/// `int32`; then the issuer as a string.
public struct Adjustment: BinderParcelable, Equatable, Sendable {

    public var package: String?

    /// The key of the notification to adjust.
    public var key: String?

    /// Why the assistant made the adjustment.
    public var explanation: String?

    /// The adjustments, keyed by `Adjustment.KEY_*`, such as
    /// `key_importance`.
    public var signals: Bundle?

    public var user: Int32

    /// The assistant that made the adjustment.
    public var issuer: String?

    public init(
        package: String?, key: String?, explanation: String? = nil, signals: Bundle? = nil, user: Int32,
        issuer: String? = nil
    ) {
        self.package = package
        self.key = key
        self.explanation = explanation
        self.signals = signals
        self.user = user
        self.issuer = issuer
    }

    public init(from reader: inout Parcel.Reader) throws {
        package = try reader.readInt32() == 1 ? try reader.readString() : nil
        key = try reader.readInt32() == 1 ? try reader.readString() : nil
        explanation = try reader.readInt32() == 1 ? try reader.readCharSequence() : nil
        signals = try reader.readBundle()
        user = try reader.readInt32()
        issuer = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        for value in [package, key] {
            if let value {
                parcel.append(Int32(1))
                parcel.append(value)
            } else {
                parcel.append(Int32(0))
            }
        }
        if let explanation {
            parcel.append(Int32(1))
            parcel.appendCharSequence(explanation)
        } else {
            parcel.append(Int32(0))
        }
        try parcel.appendBundle(signals)
        parcel.append(user)
        parcel.appendOptionalString(issuer)
    }
}
