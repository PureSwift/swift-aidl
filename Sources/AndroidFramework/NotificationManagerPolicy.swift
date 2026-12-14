import Binder

/// A namespace for types nested in `android.app.NotificationManager`.
public enum NotificationManager {}

extension NotificationManager {

    /// `android.app.NotificationManager.Policy`: the Do Not Disturb policy,
    /// as bit masks and sender types.
    ///
    /// Matches `Policy.writeToParcel`, unchanged from Android 11 through 16:
    /// the priority categories, call senders, message senders, suppressed
    /// visual effects, state and conversation senders, each an `int32`.
    public struct Policy: BinderParcelable, Hashable, Sendable {

        /// `PRIORITY_CATEGORY_*` bits, such as `PRIORITY_CATEGORY_ALARMS`
        /// (`1 << 5`).
        public var priorityCategories: Int32

        /// `PRIORITY_SENDERS_*`: `0` any, `1` contacts, `2` starred.
        public var priorityCallSenders: Int32

        /// `PRIORITY_SENDERS_*`.
        public var priorityMessageSenders: Int32

        /// `SUPPRESSED_EFFECT_*` bits, or `-1` when unset.
        public var suppressedVisualEffects: Int32

        /// `STATE_*` bits, such as `STATE_HAS_PRIORITY_CHANNELS` (`1`), or
        /// `-1` when unset.
        public var state: Int32

        /// `CONVERSATION_SENDERS_*`, or `-1` when unset.
        public var priorityConversationSenders: Int32

        public init(
            priorityCategories: Int32, priorityCallSenders: Int32, priorityMessageSenders: Int32,
            suppressedVisualEffects: Int32 = -1, state: Int32 = -1, priorityConversationSenders: Int32 = -1
        ) {
            self.priorityCategories = priorityCategories
            self.priorityCallSenders = priorityCallSenders
            self.priorityMessageSenders = priorityMessageSenders
            self.suppressedVisualEffects = suppressedVisualEffects
            self.state = state
            self.priorityConversationSenders = priorityConversationSenders
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                priorityCategories: try reader.readInt32(), priorityCallSenders: try reader.readInt32(),
                priorityMessageSenders: try reader.readInt32(), suppressedVisualEffects: try reader.readInt32(),
                state: try reader.readInt32(), priorityConversationSenders: try reader.readInt32()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            for value in [
                priorityCategories, priorityCallSenders, priorityMessageSenders, suppressedVisualEffects, state,
                priorityConversationSenders,
            ] {
                parcel.append(value)
            }
        }
    }
}
