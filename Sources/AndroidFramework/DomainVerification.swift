import Binder

/// `android.content.pm.verify.domain.DomainOwner`: an app that can open a web
/// domain's links.
///
/// Matches `DomainOwner.writeToParcel`, unchanged from Android 12, which added
/// it, through 16.
public struct DomainOwner: BinderParcelable, Hashable, Sendable {

    public var packageName: String

    /// The user can choose another app instead.
    public var isOverrideable: Bool

    public init(packageName: String, isOverrideable: Bool) {
        self.packageName = packageName
        self.isOverrideable = isOverrideable
    }

    public init(from reader: inout Parcel.Reader) throws {
        isOverrideable = try reader.readInt32() & 0x2 != 0
        // Java fails on null.
        guard let packageName = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.packageName = packageName
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(isOverrideable ? 0x2 : 0))
        parcel.append(packageName)
    }
}

/// `android.content.pm.verify.domain.DomainVerificationInfo`: which of an
/// app's web domains have been verified as its own.
///
/// Matches `DomainVerificationInfo.writeToParcel`, unchanged from Android 12,
/// which added it, through 16. The domains are written as ``DomainSet`` writes
/// them, but in a map.
public struct DomainVerificationInfo: BinderParcelable, Hashable, Sendable {

    /// A UUID, which changes when the app is updated.
    public var identifier: String

    public var packageName: String

    /// `STATE_*` by domain.
    public var hostStates: [String: Int32]

    public init(identifier: String, packageName: String, hostStates: [String: Int32]) {
        self.identifier = identifier
        self.packageName = packageName
        self.hostStates = hostStates
    }

    public init(from reader: inout Parcel.Reader) throws {
        // Java fails on null.
        guard let identifier = try reader.readString(), let packageName = try reader.readString() else {
            throw ParcelError.invalidLength(-1)
        }
        self.init(identifier: identifier, packageName: packageName, hostStates: try reader.readHostMap())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(identifier)
        parcel.append(packageName)
        try parcel.appendHostMap(hostStates)
    }
}

/// `android.content.pm.verify.domain.DomainVerificationUserState`: which of an
/// app's web domains a user lets it open.
///
/// Matches `DomainVerificationUserState.writeToParcel`, unchanged from Android
/// 12, which added it, through 16.
public struct DomainVerificationUserState: BinderParcelable, Hashable, Sendable {

    /// The ``DomainVerificationInfo/identifier``.
    public var identifier: String

    public var packageName: String
    public var user: UserHandle

    /// The user lets the app open links at all.
    public var isLinkHandlingAllowed: Bool

    /// `DOMAIN_STATE_NONE` (`0`), `DOMAIN_STATE_SELECTED` (`1`) or
    /// `DOMAIN_STATE_VERIFIED` (`2`) by domain.
    public var hostStates: [String: Int32]

    public init(
        identifier: String, packageName: String, user: UserHandle, isLinkHandlingAllowed: Bool,
        hostStates: [String: Int32]
    ) {
        self.identifier = identifier
        self.packageName = packageName
        self.user = user
        self.isLinkHandlingAllowed = isLinkHandlingAllowed
        self.hostStates = hostStates
    }

    public init(from reader: inout Parcel.Reader) throws {
        let bits = try reader.readInt32()
        // Java fails on null.
        guard let identifier = try reader.readString(), let packageName = try reader.readString(),
            let user = try reader.readPresent(UserHandle.self)
        else { throw ParcelError.invalidLength(-1) }
        self.init(
            identifier: identifier, packageName: packageName, user: user, isLinkHandlingAllowed: bits & 0x8 != 0,
            hostStates: try reader.readHostMap()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(isLinkHandlingAllowed ? 0x8 : 0))
        parcel.append(identifier)
        parcel.append(packageName)
        try parcel.appendPresent(user)
        try parcel.appendHostMap(hostStates)
    }
}

private extension Parcel {

    /// `DomainVerificationUtils.writeHostMap`, always inline as in
    /// ``DomainSet``, and in order of domain.
    mutating func appendHostMap(_ states: [String: Int32]) throws {
        append(false)
        try Map(states.mapValues { .int($0) }).write(to: &self)
    }
}

private extension Parcel.Reader {

    /// `DomainVerificationUtils.readHostMap`: the map, or a blob with it.
    mutating func readHostMap() throws -> [String: Int32] {
        let map: Map?
        if try readBool() {
            var blob = Parcel(bytes: try readBlob()).reader()
            map = try Map.read(from: &blob)
        } else {
            map = try Map.read(from: &self)
        }
        var states = [String: Int32]()
        for entry in map?.entries ?? [] {
            guard case let .string(host) = entry.key, case let .int(state) = entry.value else {
                throw ParcelableClassError(expected: "java.lang.Integer", actual: "\(entry.value)")
            }
            states[host] = state
        }
        return states
    }
}
