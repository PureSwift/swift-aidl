import Binder

/// `android.content.ComponentName`: an application component, by package and
/// class name.
///
/// Matches `ComponentName.writeToParcel`: the package, then the class, each as
/// a `String16`. Java rejects either being null when it reads them, so this
/// does too.
public struct ComponentName: BinderParcelable, Hashable, Sendable {

    /// The package that contains the component, such as `"com.example"`.
    public var packageName: String

    /// The component's fully qualified class name.
    public var className: String

    public init(packageName: String, className: String) {
        self.packageName = packageName
        self.className = className
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let packageName = try reader.readString(), let className = try reader.readString() else {
            throw ParcelError.invalidLength(-1)
        }
        self.packageName = packageName
        self.className = className
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(packageName)
        parcel.append(className)
    }
}
