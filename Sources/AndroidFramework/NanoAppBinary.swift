import Binder

/// `android.hardware.location.NanoAppBinary`: the file of a nanoapp, header
/// included.
///
/// Matches `NanoAppBinary.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct NanoAppBinary: BinderParcelable, Hashable, Sendable {

    public var bytes: [UInt8]

    public init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    public init(from reader: inout Parcel.Reader) throws {
        bytes = try reader.readCountedBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendCountedBytes(bytes)
    }
}
