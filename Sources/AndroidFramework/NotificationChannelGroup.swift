import Binder

/// `android.app.NotificationChannelGroup`: a named group of an app's
/// notification channels, such as one per account.
///
/// Matches `NotificationChannelGroup.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 11–13 | ID as a byte-marked `String16`; name as a `CharSequence`; description as a byte-marked `String16`; channels as a parcelable list; blocked; user-locked fields |
/// | 14+ | the name becomes a byte-marked `String16`, and the channels a byte marker and a ``ParceledListSlice`` |
///
/// From Android 14, channels that do not fit in the parcel are left with the
/// sender. ``channels`` then holds those that did, and ``allChannels()`` asks
/// the sender for the rest.
public struct NotificationChannelGroup: BinderParcelable, Sendable {

    public var id: String?

    /// The user-visible name. From Android 14, its styles are not sent, and
    /// Java reads a missing name as empty.
    public var name: CharSequence?

    public var description: String?

    /// The group's channels: all of them when writing, and those that fit in
    /// the parcel when reading. See ``hasMoreChannels``.
    public var channels: [NotificationChannel]

    /// Whether the user blocked the whole group.
    public var isBlocked: Bool

    /// Which fields the user changed, `USER_LOCKED_*` flags.
    public var userLockedFields: Int32

    /// The received slice, kept when some channels were left with the sender.
    private var channelSlice: ParceledListSlice?

    public init(
        id: String?, name: CharSequence?, description: String? = nil, channels: [NotificationChannel] = [],
        isBlocked: Bool = false, userLockedFields: Int32 = 0
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.channels = channels
        self.isBlocked = isBlocked
        self.userLockedFields = userLockedFields
    }

    /// Whether the sender has channels that did not fit in the parcel, which
    /// ``allChannels()`` fetches.
    public var hasMoreChannels: Bool {
        channelSlice != nil
    }

    /// Every channel in the group, asking the sender for those that did not
    /// fit in the parcel.
    public func allChannels() async throws -> [NotificationChannel] {
        guard let channelSlice else { return channels }
        return try await channelSlice.elements(as: NotificationChannel.self)
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(id: nil, name: nil)
        id = try reader.readByteMarkedString()
        if AndroidRelease.current >= .android14 {
            name = CharSequence(try reader.readByteMarkedString() ?? "")
            description = try reader.readByteMarkedString()
            if try reader.readInt32() != 0 {
                // `readParcelable(…, ParceledListSlice.class).getList()`.
                let className = try reader.readString()
                guard className == Self.sliceClassName else {
                    throw ParcelableClassError(expected: Self.sliceClassName, actual: className ?? "null")
                }
                let slice = try ParceledListSlice(from: &reader, elementType: NotificationChannel.self)
                channels = try slice.inlineElements(as: NotificationChannel.self)
                if !slice.isComplete { channelSlice = slice }
            }
        } else {
            name = try reader.readCharSequence()
            description = try reader.readByteMarkedString()
            channels = try reader.readParcelableArray(NotificationChannel.self) ?? []
        }
        isBlocked = try reader.readBool()
        userLockedFields = try reader.readInt32()
    }

    /// Writes ``channels``; channels still with the sender of a received
    /// group are not sent on.
    public func write(to parcel: inout Parcel) throws {
        parcel.appendByteMarkedString(id)
        if AndroidRelease.current >= .android14 {
            parcel.appendByteMarkedString(name?.string)
            parcel.appendByteMarkedString(description)
            parcel.append(Int32(1))
            parcel.append(Self.sliceClassName)
            try ParceledListSlice(channels).write(to: &parcel)
        } else {
            try parcel.appendCharSequence(name)
            parcel.appendByteMarkedString(description)
            try parcel.appendParcelableArray(channels)
        }
        parcel.append(isBlocked)
        parcel.append(userLockedFields)
    }

    /// The class `writeParcelable` names for the channel slice.
    static let sliceClassName = "android.content.pm.ParceledListSlice"
}

extension NotificationChannelGroup: Equatable {

    /// Equal when their fields and ``channels`` are; channels still with a
    /// sender are not compared.
    public static func == (lhs: NotificationChannelGroup, rhs: NotificationChannelGroup) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name && lhs.description == rhs.description
            && lhs.channels == rhs.channels && lhs.isBlocked == rhs.isBlocked
            && lhs.userLockedFields == rhs.userLockedFields && lhs.hasMoreChannels == rhs.hasMoreChannels
    }
}
