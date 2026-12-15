import Binder
import SystemPackage

/// `android.view.InputChannel`: one end of the socket that carries input
/// events to a window.
///
/// Matches `InputChannel.writeToParcel`: whether there is a channel, then the
/// native ``Endpoint``.
///
/// Like ``ParcelFileDescriptor``, this does not own its descriptor: close the
/// one you receive with ``close()``. The events on the socket are in a native
/// format that changes between releases, which this package does not decode.
public struct InputChannel: BinderParcelable, Hashable, Sendable {

    /// The native `InputChannel`.
    ///
    /// Matches its layout for ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 11 | the name as a C string, the token, then the descriptor |
    /// | 12 | the token first, then the name as a string and the descriptor |
    /// | 15 | a structured parcelable, `InputChannelCore`: its size, the name, the descriptor as a ``ParcelFileDescriptor`` and the token |
    public struct Endpoint: BinderParcelable, Sendable {

        /// Names the channel in logs.
        public var name: String

        /// Identifies the channel to the input dispatcher; both ends have the
        /// same one.
        public var token: any IBinder

        /// The socket.
        public var fileDescriptor: FileDescriptor

        public init(name: String, token: any IBinder, fileDescriptor: FileDescriptor) {
            self.name = name
            self.token = token
            self.fileDescriptor = fileDescriptor
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            if release >= .android15 {
                let size = try reader.readInt32()
                guard size >= 4, size.isMultiple(of: 4) else { throw ParcelError.invalidLength(size) }
                let end = reader.remaining - (Int(size) - 4)
                guard end >= 0 else { throw ParcelError.endOfParcel }
                guard let name = try reader.readString(),
                      let file = try reader.readPresent(ParcelFileDescriptor.self),
                      let token = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
                guard reader.remaining >= end else { throw ParcelError.endOfParcel }
                // Fields a later version added.
                _ = try reader.read(count: reader.remaining - end)
                self.init(name: name, token: token, fileDescriptor: file.fileDescriptor)
                return
            }
            let cString = release == .android11 ? try reader.readCString() : nil
            guard let token = try reader.readStrongBinder(),
                  let name = try cString ?? reader.readString(),
                  let fileDescriptor = try reader.readFileDescriptor() else { throw ParcelError.invalidLength(-1) }
            self.init(name: name, token: token, fileDescriptor: fileDescriptor)
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            if release >= .android15 {
                var payload = Parcel()
                try writeCore(to: &payload)
                parcel.append(Int32(payload.count) + 4)
                // Binder objects cannot be copied between parcels.
                try writeCore(to: &parcel)
                return
            }
            if release == .android11 { parcel.appendCString(name) }
            parcel.appendStrongBinder(token)
            if release != .android11 { parcel.append(name) }
            parcel.append(fileDescriptor: fileDescriptor)
        }

        private func writeCore(to parcel: inout Parcel) throws {
            parcel.append(name)
            try parcel.appendPresent(ParcelFileDescriptor(fileDescriptor))
            parcel.appendStrongBinder(token)
        }
    }

    /// `nil` for a channel that was not set up or was disposed of.
    public var endpoint: Endpoint?

    public init(_ endpoint: Endpoint? = nil) {
        self.endpoint = endpoint
    }

    public init(from reader: inout Parcel.Reader) throws {
        endpoint = try reader.readPresent(Endpoint.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(endpoint)
    }

    /// Close the socket, if there is one.
    public func close() throws {
        try endpoint?.fileDescriptor.close()
    }
}

extension InputChannel.Endpoint: Hashable {

    /// Equal when they hold the same token and descriptor, and their names match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.token === rhs.token && lhs.name == rhs.name && lhs.fileDescriptor == rhs.fileDescriptor
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(token))
        hasher.combine(name)
        hasher.combine(fileDescriptor)
    }
}
