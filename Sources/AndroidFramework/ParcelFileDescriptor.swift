import Binder
import SystemPackage

/// `android.os.ParcelFileDescriptor`: an open file descriptor passed to
/// another process.
///
/// Matches `ParcelFileDescriptor.writeToParcel`: an `int32` that is `1` when a
/// comm channel follows, then the descriptor as a binder file-descriptor
/// object, then the comm channel's if there is one. The driver installs a
/// duplicate of each descriptor in the receiving process.
///
/// This type does not own its descriptors; nothing closes them for you.
///
/// - **Writing** sends copies. The descriptors written stay open here and
///   remain yours to close.
/// - **Reading** a parcel that came through the driver gives you descriptors
///   the driver installed in this process. Close them with ``close()`` when
///   done, or they leak. Reading a parcel handed directly to an object in this
///   process, with no driver involved, gives back the writer's own
///   descriptors, which the writer still owns.
///
/// A comm channel is how Java reports that the other side closed the
/// descriptor or failed; this type carries it but does not interpret it.
public struct ParcelFileDescriptor: BinderParcelable, Hashable, Sendable {

    /// The descriptor.
    public var fileDescriptor: FileDescriptor

    /// The socket Java uses to report close and error status, if any.
    public var communicationChannel: FileDescriptor?

    public init(_ fileDescriptor: FileDescriptor, communicationChannel: FileDescriptor? = nil) {
        self.fileDescriptor = fileDescriptor
        self.communicationChannel = communicationChannel
    }

    public init(from reader: inout Parcel.Reader) throws {
        let hasCommunicationChannel = try reader.readInt32() != 0
        guard let fileDescriptor = try reader.readFileDescriptor() else {
            throw ParcelError.invalidLength(-1)
        }
        self.fileDescriptor = fileDescriptor
        if hasCommunicationChannel {
            guard let channel = try reader.readFileDescriptor() else {
                throw ParcelError.invalidLength(-1)
            }
            self.communicationChannel = channel
        } else {
            self.communicationChannel = nil
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(communicationChannel == nil ? 0 : 1))
        parcel.append(fileDescriptor: fileDescriptor)
        if let communicationChannel {
            parcel.append(fileDescriptor: communicationChannel)
        }
    }

    /// Close the descriptor and the comm channel.
    public func close() throws {
        defer { try? communicationChannel?.close() }
        try fileDescriptor.close()
    }
}
