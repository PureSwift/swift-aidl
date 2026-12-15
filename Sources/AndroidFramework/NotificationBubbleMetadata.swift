import Binder

extension Notification {

    /// `android.app.Notification.BubbleMetadata`: how a notification appears
    /// as a floating bubble.
    ///
    /// Matches `BubbleMetadata.writeToParcel`, unchanged from Android 11
    /// through 16. Java sends an empty shortcut ID as none.
    public struct BubbleMetadata: BinderParcelable, Equatable, Sendable {

        /// Opens the expanded bubble. `nil` when a shortcut does.
        public var intent: PendingIntent?

        public var icon: Icon?

        /// The expanded height in density-independent pixels.
        public var desiredHeight: Int32 = 0

        /// `FLAG_AUTO_EXPAND_BUBBLE` (`1`) and
        /// `FLAG_SUPPRESS_NOTIFICATION` (`2`), among others.
        public var flags: Int32 = 0

        /// Sent when the user dismisses the bubble.
        public var deleteIntent: PendingIntent?

        /// A dimension resource for the expanded height, `0` for none.
        public var desiredHeightResId: Int32 = 0

        public var shortcutId: String?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            intent = try reader.readPresent(PendingIntent.self)
            icon = try reader.readPresent(Icon.self)
            desiredHeight = try reader.readInt32()
            flags = try reader.readInt32()
            deleteIntent = try reader.readPresent(PendingIntent.self)
            desiredHeightResId = try reader.readInt32()
            if try reader.readInt32() != 0 { shortcutId = try reader.readString8() }
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendPresent(intent)
            try parcel.appendPresent(icon)
            parcel.append(desiredHeight)
            parcel.append(flags)
            try parcel.appendPresent(deleteIntent)
            parcel.append(desiredHeightResId)
            parcel.appendPresentString8(shortcutId?.isEmpty == true ? nil : shortcutId)
        }
    }
}

extension Parcel {

    /// `1` and a `String8`, or `0`.
    mutating func appendPresentString8(_ string: String?) {
        append(Int32(string == nil ? 0 : 1))
        if let string { appendString8(string) }
    }
}
