import Binder

/// `android.content.pm.ChangedPackages`: the packages changed since an earlier
/// sequence number.
///
/// Matches `ChangedPackages.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct ChangedPackages: BinderParcelable, Hashable, Sendable {

    /// To ask for the changes after these.
    public var sequenceNumber: Int32

    public var packageNames: [String]

    public init(sequenceNumber: Int32, packageNames: [String]) {
        self.sequenceNumber = sequenceNumber
        self.packageNames = packageNames
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            sequenceNumber: try reader.readInt32(),
            packageNames: try reader.readStringArray()?.compactMap { $0 } ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sequenceNumber)
        parcel.appendStringArray(packageNames)
    }
}
