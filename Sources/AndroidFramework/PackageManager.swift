import Binder

/// A namespace for types nested in `android.content.pm.PackageManager`.
public enum PackageManager {}

extension PackageManager {

    /// `PackageManager.Property`: a `<property>` in a manifest.
    ///
    /// Matches `Property.writeToParcel`, unchanged from Android 12, which added
    /// it, through 16: the type is among the names, and the value is last.
    public struct Property: BinderParcelable, Hashable, Sendable {

        public var name: String?
        public var packageName: String?

        /// The component it is on, or `nil` for the application.
        public var className: String?

        public var value: Value

        public enum Value: Hashable, Sendable {
            case boolean(Bool)
            case float(Float)
            case integer(Int32)

            /// A resource's ID.
            case resource(Int32)

            case string(String?)

            /// `Property.TYPE_*`.
            fileprivate var type: Int32 {
                switch self {
                case .boolean: 1
                case .float: 2
                case .integer: 3
                case .resource: 4
                case .string: 5
                }
            }
        }

        public init(name: String, packageName: String, className: String? = nil, value: Value) {
            self.name = name
            self.packageName = packageName
            self.className = className
            self.value = value
        }

        public init(from reader: inout Parcel.Reader) throws {
            name = try reader.readString()
            let type = try reader.readInt32()
            packageName = try reader.readString()
            className = try reader.readString()
            switch type {
            case 1: value = .boolean(try reader.readBool())
            case 2: value = .float(try reader.readFloat())
            case 3: value = .integer(try reader.readInt32())
            case 4: value = .resource(try reader.readInt32())
            case 5: value = .string(try reader.readString())
            // Java gives a null property.
            default: throw ParcelError.invalidLength(type)
            }
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendOptionalString(name)
            parcel.append(value.type)
            parcel.appendOptionalString(packageName)
            parcel.appendOptionalString(className)
            switch value {
            case let .boolean(value): parcel.append(value)
            case let .float(value): parcel.appendFloat(value)
            case let .integer(value), let .resource(value): parcel.append(value)
            case let .string(value): parcel.appendOptionalString(value)
            }
        }
    }

    /// `PackageManager.ComponentEnabledSetting`: whether to enable a component
    /// or an app.
    ///
    /// Matches `ComponentEnabledSetting.writeToParcel`, unchanged from Android
    /// 13, which added it, through 16: a bit for each name that is present,
    /// those, then the state and flags.
    public struct ComponentEnabledSetting: BinderParcelable, Hashable, Sendable {

        /// The app, when the setting is for all of it.
        public var packageName: String?

        /// The component, when the setting is for one.
        public var componentName: ComponentName?

        /// `COMPONENT_ENABLED_STATE_*`.
        public var enabledState: Int32

        /// `DONT_KILL_APP` (`1`) and `SYNCHRONOUS` (`2`).
        public var enabledFlags: Int32

        public init(componentName: ComponentName, enabledState: Int32, enabledFlags: Int32 = 0) {
            self.componentName = componentName
            self.enabledState = enabledState
            self.enabledFlags = enabledFlags
        }

        public init(packageName: String, enabledState: Int32, enabledFlags: Int32 = 0) {
            self.packageName = packageName
            self.enabledState = enabledState
            self.enabledFlags = enabledFlags
        }

        public init(from reader: inout Parcel.Reader) throws {
            let bits = try reader.readInt32()
            packageName = bits & 0x1 == 0 ? nil : try reader.readString()
            componentName = bits & 0x2 == 0 ? nil : try reader.readPresent(ComponentName.self)
            enabledState = try reader.readInt32()
            enabledFlags = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(Int32((packageName == nil ? 0 : 0x1) | (componentName == nil ? 0 : 0x2)))
            if let packageName { parcel.append(packageName) }
            if let componentName { try parcel.appendPresent(componentName) }
            parcel.append(enabledState)
            parcel.append(enabledFlags)
        }
    }
}
