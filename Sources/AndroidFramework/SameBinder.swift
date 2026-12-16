import Binder

/// Compares a binder by identity, so that a type which has one can be
/// `Equatable` without spelling out every field.
@propertyWrapper
public struct SameBinder: Equatable, Sendable {

    public var wrappedValue: (any IBinder)?

    public init(wrappedValue: (any IBinder)?) {
        self.wrappedValue = wrappedValue
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.wrappedValue === rhs.wrappedValue
    }
}

/// ``SameBinder`` for a list, in order.
@propertyWrapper
public struct SameBinders: Equatable, Sendable {

    public var wrappedValue: [any IBinder]

    public init(wrappedValue: [any IBinder]) {
        self.wrappedValue = wrappedValue
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.wrappedValue.elementsEqual(rhs.wrappedValue) { $0 === $1 }
    }
}
