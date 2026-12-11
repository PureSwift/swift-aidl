import Binder

/// `android.net.wifi.OuiKeyedData`: vendor data keyed by the vendor's OUI.
/// Android 15 added it.
///
/// Matches `OuiKeyedData.writeToParcel`: the OUI as an `int32`, then the data
/// as a nullable `PersistableBundle`.
public struct OuiKeyedData: BinderParcelable, Equatable, Sendable {

    /// The vendor's 24-bit organizationally unique identifier.
    public var oui: Int32

    public var data: PersistableBundle?

    public init(oui: Int32, data: PersistableBundle?) {
        self.oui = oui
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(oui: try reader.readInt32(), data: try reader.readBundle().map { PersistableBundle($0.values) })
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(oui)
        try parcel.appendBundle(data.map { Bundle($0.values) })
    }
}
