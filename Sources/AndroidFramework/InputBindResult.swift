import Binder

/// `com.android.internal.inputmethod.InputBindResult`: what the input method
/// manager answers when an app asks to start typing.
///
/// Matches `InputBindResult.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the result, session, channel, ID, sequence and ``screenMatrix`` |
/// | 12 | ``isSuppressingSpellChecker`` in place of the matrix |
/// | 13 | ``accessibilitySessions`` added, and the matrix back |
/// | 15 | no matrix |
public struct InputBindResult: BinderParcelable, Sendable {

    /// `ResultCode.*`. The other fields may be missing, depending on it.
    public var result: Int32

    /// The `IInputMethodSession` to talk to the input method with.
    public var method: (any IBinder)?

    /// The `IAccessibilityInputMethodSession` of each accessibility service,
    /// by the service's ID. Android 13 and later.
    ///
    /// A service Java sent with no session is left out.
    public var accessibilitySessions: [Int32: any IBinder]?

    /// Sends input events to the input method.
    public var channel: InputChannel?

    /// The input method's ID, as ``InputMethodInfo`` has it.
    public var id: String?

    /// The sequence number of this binding.
    public var sequence: Int32

    /// Nine values, as `Matrix.getValues` gives them, that map the app's
    /// virtual display to the screen. Android 11, 13 and 14.
    public var screenMatrix: [Float]?

    /// Whether the input method asks for no spell checker. Android 12 and later.
    public var isSuppressingSpellChecker: Bool

    public init(
        result: Int32, method: (any IBinder)? = nil, accessibilitySessions: [Int32: any IBinder]? = nil,
        channel: InputChannel? = nil, id: String? = nil, sequence: Int32 = -1,
        screenMatrix: [Float]? = nil, isSuppressingSpellChecker: Bool = false
    ) {
        self.result = result
        self.method = method
        self.accessibilitySessions = accessibilitySessions
        self.channel = channel
        self.id = id
        self.sequence = sequence
        self.screenMatrix = screenMatrix
        self.isSuppressingSpellChecker = isSuppressingSpellChecker
    }

    private static func hasMatrix(_ release: AndroidRelease) -> Bool {
        release == .android11 || release == .android13 || release == .android14
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(result: try reader.readInt32())
        method = try reader.readStrongBinder()
        if release >= .android13 {
            let count = try reader.readInt32()
            if count >= 0 {
                var sessions = [Int32: any IBinder]()
                for _ in 0 ..< count {
                    let id = try reader.readInt32()
                    sessions[id] = try reader.readStrongBinder()
                }
                accessibilitySessions = sessions
            }
        }
        channel = try reader.readPresent(InputChannel.self)
        id = try reader.readString()
        sequence = try reader.readInt32()
        if Self.hasMatrix(release) { screenMatrix = try reader.readFloatArray() }
        if release >= .android12 { isSuppressingSpellChecker = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(result)
        parcel.appendStrongBinder(method)
        if release >= .android13 {
            parcel.append(Int32(accessibilitySessions?.count ?? -1))
            // A SparseArray is in key order.
            for (id, session) in (accessibilitySessions ?? [:]).sorted(by: { $0.key < $1.key }) {
                parcel.append(id)
                parcel.appendStrongBinder(session)
            }
        }
        try parcel.appendPresent(channel)
        parcel.appendOptionalString(id)
        parcel.append(sequence)
        if Self.hasMatrix(release) { parcel.appendFloatArray(screenMatrix) }
        if release >= .android12 { parcel.append(isSuppressingSpellChecker) }
    }
}

extension InputBindResult: Hashable {

    /// Equal when they hold the same binder objects and their fields match.
    public static func == (lhs: InputBindResult, rhs: InputBindResult) -> Bool {
        lhs.result == rhs.result && lhs.method === rhs.method
            && lhs.accessibilitySessions?.mapValues(ObjectIdentifier.init)
                == rhs.accessibilitySessions?.mapValues(ObjectIdentifier.init)
            && lhs.channel == rhs.channel && lhs.id == rhs.id && lhs.sequence == rhs.sequence
            && lhs.screenMatrix == rhs.screenMatrix && lhs.isSuppressingSpellChecker == rhs.isSuppressingSpellChecker
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(result)
        hasher.combine(id)
        hasher.combine(sequence)
    }
}
