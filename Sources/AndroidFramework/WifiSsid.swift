import Binder

/// `android.net.wifi.WifiSsid`: the raw bytes of a Wi-Fi network's SSID.
///
/// Matches `WifiSsid.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 11–12 | the length as an `int32`, then the bytes as a byte array |
/// | 13+ | the bytes as a byte array |
public struct WifiSsid: BinderParcelable, Hashable, Sendable {

    public var bytes: [UInt8]

    public init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    /// An SSID from its UTF-8 text.
    public init(_ text: String) {
        self.bytes = Array(text.utf8)
    }

    /// The SSID as UTF-8 text, or `nil` when it isn't valid UTF-8.
    public var text: String? {
        String(validating: bytes, as: UTF8.self)
    }

    public init(from reader: inout Parcel.Reader) throws {
        if AndroidRelease.current >= .android13 {
            guard let bytes = try reader.readBytes() else { throw ParcelError.invalidLength(-1) }
            self.bytes = bytes
        } else {
            // `readByteArray` into a buffer of the given length, which throws
            // unless the array has the same length.
            let count = try reader.readInt32()
            guard let bytes = try reader.readBytes(), bytes.count == count else {
                throw ParcelError.invalidLength(count)
            }
            self.bytes = bytes
        }
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current < .android13 {
            parcel.append(Int32(bytes.count))
        }
        parcel.append(bytes: bytes)
    }
}
