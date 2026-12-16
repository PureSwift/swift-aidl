import Binder

/// `android.view.textclassifier.SystemTextClassifierMetadata`: who asks the
/// system text classifier, and which one it is to use.
///
/// Matches `SystemTextClassifierMetadata.writeToParcel`, unchanged from
/// Android 11 through 16.
public struct SystemTextClassifierMetadata: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.view.textclassifier.SystemTextClassifierMetadata" }

    public var callingPackageName: String?
    public var userId: Int32

    /// Use the one that comes with the device, whatever the settings say.
    public var useDefaultTextClassifier = false

    public init(callingPackageName: String?, userId: Int32, useDefaultTextClassifier: Bool = false) {
        self.callingPackageName = callingPackageName
        self.userId = userId
        self.useDefaultTextClassifier = useDefaultTextClassifier
    }

    public init(from reader: inout Parcel.Reader) throws {
        callingPackageName = try reader.readString()
        userId = try reader.readInt32()
        useDefaultTextClassifier = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(callingPackageName)
        parcel.append(userId)
        parcel.append(useDefaultTextClassifier)
    }
}
