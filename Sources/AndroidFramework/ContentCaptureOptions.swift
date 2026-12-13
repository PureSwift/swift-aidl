import Binder

/// `android.content.ContentCaptureOptions`: how an app captures content for
/// the content capture service.
///
/// Matches `ContentCaptureOptions.writeToParcel` for
/// ``AndroidRelease/current``: whether the options are lite, as an `int32`,
/// then the logging level. Lite options end there. Full ones go on with the
/// ``Settings``, then the allowed components with `writeArraySet`: a count
/// (`-1` for null), then each as `writeValue` writes a ``ComponentName``.
public struct ContentCaptureOptions: BinderParcelable, Equatable, Sendable {

    /// `ContentCaptureManager.LOGGING_LEVEL_*`: `0` off, `1` debug, `2`
    /// verbose.
    public var loggingLevel: Int32

    /// The full options; `nil` for lite options, which only carry the
    /// logging level.
    public var settings: Settings?

    /// The full options.
    public struct Settings: Equatable, Sendable {

        public var maxBufferSize: Int32
        public var idleFlushingFrequencyMs: Int32
        public var textChangeFlushingFrequencyMs: Int32
        public var logHistorySize: Int32

        /// Not written before Android 14.
        public var disableFlushForViewTreeAppearing: Bool

        /// Whether the content capture receiver is enabled. Not written
        /// before Android 15.
        public var enableReceiver: Bool

        /// Not written before Android 15.
        public var contentProtection: ContentProtectionOptions

        /// The components allowed to capture content; `nil` for all. Java
        /// writes an `ArraySet`, in hash order; these are written in the
        /// order given.
        public var allowedComponents: [ComponentName]?

        public init(
            maxBufferSize: Int32, idleFlushingFrequencyMs: Int32, textChangeFlushingFrequencyMs: Int32,
            logHistorySize: Int32, disableFlushForViewTreeAppearing: Bool = false, enableReceiver: Bool = true,
            contentProtection: ContentProtectionOptions = ContentProtectionOptions(),
            allowedComponents: [ComponentName]? = nil
        ) {
            self.maxBufferSize = maxBufferSize
            self.idleFlushingFrequencyMs = idleFlushingFrequencyMs
            self.textChangeFlushingFrequencyMs = textChangeFlushingFrequencyMs
            self.logHistorySize = logHistorySize
            self.disableFlushForViewTreeAppearing = disableFlushForViewTreeAppearing
            self.enableReceiver = enableReceiver
            self.contentProtection = contentProtection
            self.allowedComponents = allowedComponents
        }
    }

    /// `ContentCaptureOptions.ContentProtectionOptions`, written inline from
    /// Android 15: whether the receiver is enabled, as an `int32`, the
    /// buffer size, the required and optional groups, each a count followed
    /// by every group with `writeStringList`, then the optional groups
    /// threshold.
    public struct ContentProtectionOptions: Equatable, Sendable {

        public var enableReceiver: Bool
        public var bufferSize: Int32
        public var requiredGroups: [[String?]]
        public var optionalGroups: [[String?]]

        /// How many optional groups must match.
        public var optionalGroupsThreshold: Int32

        public init(
            enableReceiver: Bool = false, bufferSize: Int32 = 150, requiredGroups: [[String?]] = [],
            optionalGroups: [[String?]] = [], optionalGroupsThreshold: Int32 = 0
        ) {
            self.enableReceiver = enableReceiver
            self.bufferSize = bufferSize
            self.requiredGroups = requiredGroups
            self.optionalGroups = optionalGroups
            self.optionalGroupsThreshold = optionalGroupsThreshold
        }

        init(from reader: inout Parcel.Reader) throws {
            func groups() throws -> [[String?]] {
                let count = try reader.readInt32()
                guard count >= 0 else { return [] }
                return try (0..<count).map { _ in try reader.readStringArray() ?? [] }
            }
            enableReceiver = try reader.readBool()
            bufferSize = try reader.readInt32()
            requiredGroups = try groups()
            optionalGroups = try groups()
            optionalGroupsThreshold = try reader.readInt32()
        }

        func write(to parcel: inout Parcel) {
            parcel.append(enableReceiver)
            parcel.append(bufferSize)
            for groups in [requiredGroups, optionalGroups] {
                parcel.append(Int32(groups.count))
                for group in groups { parcel.appendStringArray(group) }
            }
            parcel.append(optionalGroupsThreshold)
        }
    }

    public init(loggingLevel: Int32, settings: Settings?) {
        self.loggingLevel = loggingLevel
        self.settings = settings
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let lite = try reader.readBool()
        loggingLevel = try reader.readInt32()
        guard !lite else {
            settings = nil
            return
        }
        var settings = Settings(
            maxBufferSize: try reader.readInt32(), idleFlushingFrequencyMs: try reader.readInt32(),
            textChangeFlushingFrequencyMs: try reader.readInt32(), logHistorySize: try reader.readInt32()
        )
        if release >= .android14 { settings.disableFlushForViewTreeAppearing = try reader.readBool() }
        if release >= .android15 {
            settings.enableReceiver = try reader.readBool()
            settings.contentProtection = try ContentProtectionOptions(from: &reader)
        }
        settings.allowedComponents = try reader.readParcelableList(ComponentName.self)
        self.settings = settings
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(settings == nil)
        parcel.append(loggingLevel)
        guard let settings else { return }
        for value in [
            settings.maxBufferSize, settings.idleFlushingFrequencyMs, settings.textChangeFlushingFrequencyMs,
            settings.logHistorySize,
        ] {
            parcel.append(value)
        }
        if release >= .android14 { parcel.append(settings.disableFlushForViewTreeAppearing) }
        if release >= .android15 {
            parcel.append(settings.enableReceiver)
            settings.contentProtection.write(to: &parcel)
        }
        try parcel.appendParcelableList(settings.allowedComponents)
    }
}
