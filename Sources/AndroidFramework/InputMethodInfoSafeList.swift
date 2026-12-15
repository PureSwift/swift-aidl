import Binder

/// `com.android.internal.inputmethod.InputMethodInfoSafeList`: a list of
/// input methods that may be too large for a transaction.
///
/// Matches `InputMethodInfoSafeList.writeToParcel`, unchanged from Android 15,
/// which added it, through 16: a blob holding a separate parcel with the input
/// methods as a typed array, or a null blob when there are none.
///
/// The blob can be read in place or from shared memory. It is always written
/// in place, so a very long list can exceed the transaction size limit.
public struct InputMethodInfoSafeList: BinderParcelable, Equatable, Sendable {

    public var inputMethods: [InputMethodInfo]

    public init(_ inputMethods: [InputMethodInfo] = []) {
        self.inputMethods = inputMethods
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        var blob = reader
        if try blob.readInt32() == -1 {
            reader = blob
            return
        }
        var contents = Parcel(bytes: try reader.readBlob()).reader()
        inputMethods = try contents.readTypedArray(InputMethodInfo.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        guard !inputMethods.isEmpty else {
            parcel.append(Int32(-1))
            return
        }
        var contents = Parcel()
        try contents.appendTypedArray(inputMethods)
        parcel.appendBlob(contents.bytes)
    }
}
