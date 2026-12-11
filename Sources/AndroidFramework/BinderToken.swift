import Binder

/// An `IBinder` the framework uses only as an opaque token, such as an
/// activity or task fragment token. Written as a strong binder; equal when
/// they hold the same binder object.
public struct BinderToken: Hashable, Sendable {

    public var binder: any IBinder

    public init(_ binder: any IBinder) {
        self.binder = binder
    }

    public static func == (lhs: BinderToken, rhs: BinderToken) -> Bool {
        lhs.binder === rhs.binder
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(binder))
    }
}

extension Parcel {

    /// `writeStrongBinder` of a token, or a null binder.
    mutating func appendToken(_ token: BinderToken?) {
        appendStrongBinder(token?.binder)
    }
}

extension Parcel.Reader {

    /// `readStrongBinder` as a token.
    mutating func readToken() throws -> BinderToken? {
        try readStrongBinder().map(BinderToken.init)
    }
}
