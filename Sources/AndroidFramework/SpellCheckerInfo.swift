import Binder

/// `android.view.textservice.SpellCheckerInfo`: an installed spell checker.
///
/// Matches `SpellCheckerInfo.writeToParcel`, unchanged from Android 11 through
/// 16: the label resource as an `int32`, the id and settings activity as
/// strings, the service's ``ResolveInfo`` in place, then each
/// ``SpellCheckerSubtype`` with `writeTypedList`.
public struct SpellCheckerInfo: BinderParcelable, Equatable, Sendable {

    public var labelResourceId: Int32

    /// The service's component, such as `"com.example/.SpellChecker"`.
    public var id: String?
    public var settingsActivityName: String?
    public var service: ResolveInfo
    public var subtypes: [SpellCheckerSubtype]

    public init(
        labelResourceId: Int32 = 0, id: String?, settingsActivityName: String? = nil, service: ResolveInfo,
        subtypes: [SpellCheckerSubtype] = []
    ) {
        self.labelResourceId = labelResourceId
        self.id = id
        self.settingsActivityName = settingsActivityName
        self.service = service
        self.subtypes = subtypes
    }

    public init(from reader: inout Parcel.Reader) throws {
        labelResourceId = try reader.readInt32()
        id = try reader.readString()
        settingsActivityName = try reader.readString()
        service = try ResolveInfo(from: &reader)
        subtypes = try reader.readTypedArray(SpellCheckerSubtype.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(labelResourceId)
        parcel.appendOptionalString(id)
        parcel.appendOptionalString(settingsActivityName)
        try service.write(to: &parcel)
        try parcel.appendTypedArray(subtypes)
    }
}
