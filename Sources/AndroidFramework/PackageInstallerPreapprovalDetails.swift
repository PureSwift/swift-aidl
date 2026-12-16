import Binder

extension PackageInstaller {

    /// `PackageInstaller.PreapprovalDetails`: what to show a user who is asked
    /// to allow an install before it is downloaded.
    ///
    /// Matches `PreapprovalDetails.writeToParcel`, unchanged from Android 14,
    /// which added it, through 16.
    public struct PreapprovalDetails: BinderParcelable, Equatable, Sendable {

        public var icon: Bitmap?

        /// The app's name. Java fails if it is empty.
        public var label: CharSequence?

        /// The ICU locale ID that ``label`` is in, such as `en_US`.
        public var localeId: String?

        public var packageName: String?

        public init(icon: Bitmap? = nil, label: CharSequence, localeId: String, packageName: String) {
            self.icon = icon
            self.label = label
            self.localeId = localeId
            self.packageName = packageName
        }

        public init(from reader: inout Parcel.Reader) throws {
            // A byte with a bit for the icon, which has no other marker.
            icon = try reader.readInt32() & 0x1 == 0 ? nil : try Bitmap(from: &reader)
            label = try reader.readCharSequence()
            localeId = try reader.readString8()
            packageName = try reader.readString8()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(Int32(icon == nil ? 0 : 0x1))
            try icon?.write(to: &parcel)
            try parcel.appendCharSequence(label)
            parcel.appendString8(localeId)
            parcel.appendString8(packageName)
        }
    }
}
