import Binder

/// `android.os.Message`: what a ``Messenger`` sends to a handler.
///
/// Matches `Message.writeToParcel`, unchanged from Android 11 through 16.
public struct Message: BinderParcelable, Sendable {

    /// The handler's own code for what this is about.
    public var what: Int32
    public var arg1: Int32
    public var arg2: Int32

    /// Any parcelable. Nothing says where one ends, so a message with one is
    /// written but not read: that throws
    /// ``MessageError/unsupportedObject(className:)``.
    public var object: (any JavaParcelable)?

    /// When to handle the message, in milliseconds since boot.
    public var when: Int64 = 0
    public var data: Bundle?

    /// Where to send a reply.
    public var replyTo: Messenger?

    /// Set by the receiver, or `-1` for not set.
    public var sendingUid: Int32 = -1

    /// Set by the receiver, or `-1` for not set.
    public var workSourceUid: Int32 = -1

    public init(
        what: Int32, arg1: Int32 = 0, arg2: Int32 = 0, object: (any JavaParcelable)? = nil, data: Bundle? = nil,
        replyTo: Messenger? = nil
    ) {
        self.what = what
        self.arg1 = arg1
        self.arg2 = arg2
        self.object = object
        self.data = data
        self.replyTo = replyTo
    }

    public init(from reader: inout Parcel.Reader) throws {
        what = try reader.readInt32()
        arg1 = try reader.readInt32()
        arg2 = try reader.readInt32()
        if try reader.readInt32() != 0, let className = try reader.readString() {
            throw MessageError.unsupportedObject(className: className)
        }
        when = try reader.readInt64()
        data = try reader.readBundle()
        replyTo = try reader.readStrongBinder().map(Messenger.init(target:))
        sendingUid = try reader.readInt32()
        workSourceUid = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(what)
        parcel.append(arg1)
        parcel.append(arg2)
        parcel.append(Int32(object == nil ? 0 : 1))
        if let object { try parcel.appendParcelable(object) }
        parcel.append(when)
        try parcel.appendBundle(data)
        parcel.appendStrongBinder(replyTo?.target)
        parcel.append(sendingUid)
        parcel.append(workSourceUid)
    }
}

/// Why a ``Message`` could not be read.
public enum MessageError: Error, Hashable {

    /// The message has an object, of this Java class.
    case unsupportedObject(className: String)
}
