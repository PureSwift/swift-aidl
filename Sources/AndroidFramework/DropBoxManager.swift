import Binder

/// A namespace for types nested in `android.os.DropBoxManager`.
public enum DropBoxManager {}

extension DropBoxManager {

    /// `DropBoxManager.Entry`: a system log entry, such as a crash report.
    ///
    /// Matches `Entry.writeToParcel`, unchanged from Android 11 through 16:
    /// the tag as a string, the time as an `int64`, flags as an `int32`, then
    /// the contents, which are a byte array if the flags have
    /// `HAS_BYTE_ARRAY` (`8`) and a ``ParcelFileDescriptor`` otherwise. An
    /// entry without contents has a null byte array.
    ///
    /// A file read from a parcel is a descriptor this process owns: close it
    /// when done.
    public struct Entry: BinderParcelable, Hashable, Sendable {

        public enum Contents: Hashable, Sendable {
            case data([UInt8])

            /// Read the contents from here.
            case file(ParcelFileDescriptor)
        }

        /// What made the entry, such as `"system_app_crash"`.
        public var tag: String

        /// Milliseconds since 1970.
        public var timeMillis: Int64

        /// Nil when only the tag and time were kept.
        public var contents: Contents?

        /// Whether the contents are text, in UTF-8.
        public var isText: Bool

        /// Whether the contents must be decompressed. Java's `getInputStream`
        /// does so itself.
        public var isGzipped: Bool

        public init(
            tag: String, timeMillis: Int64, contents: Contents? = nil, isText: Bool = false, isGzipped: Bool = false
        ) {
            self.tag = tag
            self.timeMillis = timeMillis
            self.contents = contents
            self.isText = isText
            self.isGzipped = isGzipped
        }

        public init(from reader: inout Parcel.Reader) throws {
            guard let tag = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            self.tag = tag
            timeMillis = try reader.readInt64()
            let flags = try reader.readInt32()
            isText = flags & Self.text != 0
            isGzipped = flags & Self.gzipped != 0
            if flags & Self.byteArray != 0 {
                contents = try reader.readBytes().map(Contents.data)
            } else {
                contents = .file(try ParcelFileDescriptor(from: &reader))
            }
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(tag)
            parcel.append(timeMillis)
            let flags = (isText ? Self.text : 0) | (isGzipped ? Self.gzipped : 0)
            switch contents {
            case nil:
                parcel.append(flags | Self.empty | Self.byteArray)
                parcel.appendNullBytes()
            case let .data(data):
                parcel.append(flags | Self.byteArray)
                parcel.append(bytes: data)
            case let .file(file):
                parcel.append(flags)
                try file.write(to: &parcel)
            }
        }

        private static let empty: Int32 = 1
        private static let text: Int32 = 2
        private static let gzipped: Int32 = 4
        private static let byteArray: Int32 = 8
    }
}
