import Binder

/// `android.app.GameModeInfo`: a game's mode, and those it could have.
///
/// Matches `GameModeInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 13 | the active mode; the number of available modes; the available modes, as an array |
/// | 14–16 | the active mode; the available and overridden modes, as arrays; whether downscaling and frame rate overrides are allowed; the configurations, as a `writeMap` |
///
/// Modes are `GameManager.GAME_MODE_*`: standard (`1`), performance (`2`),
/// battery (`3`) or custom (`4`).
public struct GameModeInfo: BinderParcelable, Equatable, Sendable {

    public var activeGameMode: Int32
    public var availableGameModes: [Int32]

    /// The modes that the game handles itself. Android 14 added it, as it did
    /// the next ones.
    public var overriddenGameModes: [Int32]

    /// Whether the game lets its resolution be lowered.
    public var isDownscalingAllowed: Bool

    /// Whether the game lets its frame rate be held.
    public var isFpsOverrideAllowed: Bool

    /// What each mode changes, by mode. One that the game overrides, or that
    /// nobody configured, has none.
    public var configurations: [Int32: GameModeConfiguration]

    public init(
        activeGameMode: Int32, availableGameModes: [Int32], overriddenGameModes: [Int32] = [],
        isDownscalingAllowed: Bool = true, isFpsOverrideAllowed: Bool = true,
        configurations: [Int32: GameModeConfiguration] = [:]
    ) {
        self.activeGameMode = activeGameMode
        self.availableGameModes = availableGameModes
        self.overriddenGameModes = overriddenGameModes
        self.isDownscalingAllowed = isDownscalingAllowed
        self.isFpsOverrideAllowed = isFpsOverrideAllowed
        self.configurations = configurations
    }

    public init(from reader: inout Parcel.Reader) throws {
        let activeGameMode = try reader.readInt32()
        guard AndroidRelease.current >= .android14 else {
            self.init(activeGameMode: activeGameMode, availableGameModes: try reader.readCountedInt32Array())
            return
        }
        self.init(
            activeGameMode: activeGameMode,
            availableGameModes: try reader.readInt32Array() ?? [],
            overriddenGameModes: try reader.readInt32Array() ?? [],
            isDownscalingAllowed: try reader.readBool(),
            isFpsOverrideAllowed: try reader.readBool()
        )
        let entries = try reader.readArray { (try Bundle.Value(from: &$0), try Bundle.Value(from: &$0)) } ?? []
        for (key, value) in entries {
            guard case let .int(mode) = key, let configuration = try value.parcelable(as: GameModeConfiguration.self)
            else { throw GameModeInfoError.unexpectedConfiguration }
            configurations[mode] = configuration
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(activeGameMode)
        guard AndroidRelease.current >= .android14 else {
            parcel.appendCountedInt32Array(availableGameModes)
            return
        }
        parcel.appendInt32Array(availableGameModes)
        parcel.appendInt32Array(overriddenGameModes)
        parcel.append(isDownscalingAllowed)
        parcel.append(isFpsOverrideAllowed)
        parcel.append(Int32(configurations.count))
        for (mode, configuration) in configurations.sorted(by: { $0.key < $1.key }) {
            try Bundle.Value.int(mode).write(to: &parcel)
            try Bundle.Value(parcelable: configuration).write(to: &parcel)
        }
    }
}

/// Why a ``GameModeInfo`` could not be read.
public enum GameModeInfoError: Error, Equatable, Sendable {

    /// The configurations hold something other than a
    /// ``GameModeConfiguration`` by mode.
    case unexpectedConfiguration
}
