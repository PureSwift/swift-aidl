import Binder

/// `android.app.prediction.AppTarget`: an app or shortcut the system predicts
/// the user wants.
///
/// Matches `AppTarget.writeToParcel`, unchanged from Android 11 through 16:
/// the ``AppTargetId`` and ``ShortcutInfo`` with `writeTypedObject`, the
/// package name as a string and user as an `int32` when there is no shortcut,
/// the class name as a string, then the rank as an `int32`.
public struct AppTarget: BinderParcelable, Equatable, Sendable {

    /// What the target opens.
    public enum Content: Equatable, Sendable {
        case shortcut(ShortcutInfo)
        case package(String?, userId: Int32)
    }

    public var id: AppTargetId?
    public var content: Content
    public var className: String?
    public var rank: Int32

    public init(id: AppTargetId?, content: Content, className: String? = nil, rank: Int32 = 0) {
        self.id = id
        self.content = content
        self.className = className
        self.rank = rank
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readPresent(AppTargetId.self)
        if let shortcut = try reader.readPresent(ShortcutInfo.self) {
            content = .shortcut(shortcut)
        } else {
            content = .package(try reader.readString(), userId: try reader.readInt32())
        }
        className = try reader.readString()
        rank = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(id)
        switch content {
        case let .shortcut(shortcut):
            try parcel.appendPresent(shortcut)
        case let .package(name, userId):
            parcel.append(Int32(0))
            parcel.appendOptionalString(name)
            parcel.append(userId)
        }
        parcel.appendOptionalString(className)
        parcel.append(rank)
    }
}
