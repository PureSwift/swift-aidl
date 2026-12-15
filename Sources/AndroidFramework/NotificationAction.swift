import Binder

extension Notification {

    /// `android.app.Notification.Action`: a button on a notification.
    ///
    /// Matches `Action.writeToParcel` for ``AndroidRelease/current``; Android
    /// 12 added whether the device must be unlocked.
    public struct Action: BinderParcelable, Equatable, Sendable {

        public var icon: Icon?

        /// Styled text cannot be read.
        public var title: String?

        /// Sent when the user chooses the action.
        public var intent: PendingIntent?

        public var extras: Bundle? = Bundle()

        public var remoteInputs: [RemoteInput]?

        /// Whether the system may add suggested replies. `true` by default,
        /// as `Action.Builder` sets it.
        public var allowGeneratedReplies = true

        /// `SEMANTIC_ACTION_*`, such as `1` for a reply.
        public var semanticAction: Int32 = 0

        /// Whether the action depends on the notification's content, such as
        /// opening an address in it.
        public var isContextual = false

        /// Whether the device must be unlocked first. Android 12 added it.
        public var isAuthenticationRequired = false

        public init(icon: Icon? = nil, title: String?, intent: PendingIntent? = nil) {
            self.icon = icon
            self.title = title
            self.intent = intent
        }

        public init(from reader: inout Parcel.Reader) throws {
            icon = try reader.readPresent(Icon.self)
            title = try reader.readCharSequence()
            intent = try reader.readPresent(PendingIntent.self)
            extras = try reader.readBundle()
            remoteInputs = try reader.readTypedArray(RemoteInput.self)
            allowGeneratedReplies = try reader.readInt32() == 1
            semanticAction = try reader.readInt32()
            isContextual = try reader.readInt32() == 1
            if AndroidRelease.current >= .android12 { isAuthenticationRequired = try reader.readInt32() == 1 }
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendPresent(icon)
            parcel.appendCharSequence(title)
            try parcel.appendPresent(intent)
            try parcel.appendBundle(extras)
            try parcel.appendTypedArray(remoteInputs)
            parcel.append(Int32(allowGeneratedReplies ? 1 : 0))
            parcel.append(semanticAction)
            parcel.append(Int32(isContextual ? 1 : 0))
            if AndroidRelease.current >= .android12 { parcel.append(Int32(isAuthenticationRequired ? 1 : 0)) }
        }
    }
}
