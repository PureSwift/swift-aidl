import Binder

/// `android.print.PrinterId`: identifies a printer, by the print service that
/// manages it and an id local to that service.
///
/// Matches `PrinterId.writeToParcel`: the service as `writeParcelable` writes
/// it (the class name `android.content.ComponentName`, then the component's
/// fields), then the local id as a `String16`. Java rejects a null service or
/// id, so this does too.
public struct PrinterId: BinderParcelable, Hashable, Sendable {

    /// The print service that manages the printer.
    public var serviceName: ComponentName

    /// The printer's id within that service.
    public var localID: String

    public init(serviceName: ComponentName, localID: String) {
        self.serviceName = serviceName
        self.localID = localID
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard try reader.readString() == Self.componentClassName else { throw ParcelError.invalidLength(-1) }
        self.serviceName = try ComponentName(from: &reader)
        guard let localID = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.localID = localID
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Self.componentClassName)
        try serviceName.write(to: &parcel)
        parcel.append(localID)
    }

    /// The class name `writeParcelable` records for the service.
    static let componentClassName = "android.content.ComponentName"
}
