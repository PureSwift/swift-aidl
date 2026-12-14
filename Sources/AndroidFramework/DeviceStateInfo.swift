import Binder

/// `android.hardware.devicestate.DeviceStateInfo`: the device states a
/// device supports, such as folded and unfolded, and which it is in. Added
/// in Android 12.
///
/// Matches `DeviceStateInfo.writeToParcel` for ``AndroidRelease/current``:
/// the count of supported states, then each, then the base and current
/// states. Before Android 15 a state is its identifier, an `int32`; from
/// Android 15 it is a ``DeviceState`` with `writeTypedObject`.
public struct DeviceStateInfo: BinderParcelable, Hashable, Sendable {

    public var supportedStates: [DeviceState]

    /// The state the hardware reports, before any override.
    public var baseState: DeviceState
    public var currentState: DeviceState

    public init(supportedStates: [DeviceState], baseState: DeviceState, currentState: DeviceState) {
        self.supportedStates = supportedStates
        self.baseState = baseState
        self.currentState = currentState
    }

    public init(from reader: inout Parcel.Reader) throws {
        let configurations = AndroidRelease.current >= .android15
        func state() throws -> DeviceState {
            guard configurations else { return DeviceState(identifier: try reader.readInt32()) }
            guard let state = try reader.readPresent(DeviceState.self) else { throw ParcelError.invalidLength(0) }
            return state
        }
        let count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        supportedStates = try (0..<count).map { _ in try state() }
        baseState = try state()
        currentState = try state()
    }

    public func write(to parcel: inout Parcel) throws {
        let configurations = AndroidRelease.current >= .android15
        parcel.append(Int32(supportedStates.count))
        for state in supportedStates + [baseState, currentState] {
            if configurations {
                try parcel.appendPresent(state)
            } else {
                parcel.append(state.identifier)
            }
        }
    }
}

/// `android.hardware.devicestate.DeviceState.Configuration`: a device state
/// and its properties, as Android 15 and later write it.
///
/// Matches `DeviceState.Configuration.writeToParcel`: the identifier as an
/// `int32`, the name as a `String8`, then the system and physical
/// properties, each with `writeArraySet`: a count, then each as a
/// `VAL_INTEGER` value.
public struct DeviceState: BinderParcelable, Hashable, Sendable {

    public var identifier: Int32

    /// Not written before Android 15.
    public var name: String?

    /// `DeviceState.PROPERTY_*` system properties. Not written before
    /// Android 15.
    public var systemProperties: Set<Int32>

    /// `DeviceState.PROPERTY_*` physical properties, such as
    /// `PROPERTY_FOLDABLE_HARDWARE_CONFIGURATION_FOLD_IN_CLOSED` (`11`). Not
    /// written before Android 15.
    public var physicalProperties: Set<Int32>

    public init(
        identifier: Int32, name: String? = nil, systemProperties: Set<Int32> = [],
        physicalProperties: Set<Int32> = []
    ) {
        self.identifier = identifier
        self.name = name
        self.systemProperties = systemProperties
        self.physicalProperties = physicalProperties
    }

    public init(from reader: inout Parcel.Reader) throws {
        func properties() throws -> Set<Int32> {
            var properties = Set<Int32>()
            for value in try reader.readArray({ try Bundle.Value(from: &$0) }) ?? [] {
                guard case let .int(property) = value else { throw DeviceStateError.nonIntegerProperty }
                properties.insert(property)
            }
            return properties
        }
        self.init(
            identifier: try reader.readInt32(), name: try reader.readString8(), systemProperties: try properties(),
            physicalProperties: try properties()
        )
    }

    /// Writes the properties in ascending order, as Java's `ArraySet` of
    /// `Integer`s, sorted by hash, does.
    public func write(to parcel: inout Parcel) throws {
        parcel.append(identifier)
        parcel.appendString8(name)
        for properties in [systemProperties, physicalProperties] {
            parcel.append(Int32(properties.count))
            for property in properties.sorted() { try Bundle.Value.int(property).write(to: &parcel) }
        }
    }
}

/// Errors reading a ``DeviceState``.
public enum DeviceStateError: Error, Equatable, Sendable {

    /// A property that is not an `Integer`, which Java's cast rejects.
    case nonIntegerProperty
}
