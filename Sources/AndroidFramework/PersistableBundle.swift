import Binder

/// `android.os.PersistableBundle`: a ``Bundle`` limited to values that can be
/// saved to disk.
///
/// Java writes it with the same `BaseBundle.writeToParcelInner` as `Bundle`,
/// so it has the same layout and the same ``Bundle/Value`` cases; Java only
/// restricts which values it accepts (strings, numbers, booleans, their arrays,
/// and nested persistable bundles). This type does not check that, so it can
/// read whatever a peer sends.
public struct PersistableBundle: BinderParcelable, Sendable, Equatable {

    /// The entries.
    public var values: [String: Bundle.Value]

    public init(_ values: [String: Bundle.Value] = [:]) {
        self.values = values
    }

    public subscript(key: String) -> Bundle.Value? {
        get { values[key] }
        set { values[key] = newValue }
    }

    public var isEmpty: Bool {
        values.isEmpty
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.values = try Bundle(from: &reader).values
    }

    public func write(to parcel: inout Parcel) throws {
        try Bundle(values).write(to: &parcel)
    }
}
