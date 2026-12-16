import Binder

/// `android.window.SizeConfigurationBuckets`: the sizes at which an app's
/// resources change, so that it need not hear of other changes of size.
///
/// Matches `SizeConfigurationBuckets.writeToParcel` for
/// ``AndroidRelease/current``, from Android 12, which added it: a byte of
/// flags for what is set, then the arrays that are.
public struct SizeConfigurationBuckets: BinderParcelable, Hashable, Sendable {

    /// The widths, in dp, as are the next two.
    public var horizontal: [Int32]?
    public var vertical: [Int32]?
    public var smallest: [Int32]?

    /// `Configuration.SCREENLAYOUT_SIZE_*`. Android 12L and later.
    public var screenLayoutSizes: [Int32]?

    /// There are resources for long or for not long screens. Android 12L and
    /// later.
    public var isScreenLayoutLongSet = false

    public init(horizontal: [Int32]? = nil, vertical: [Int32]? = nil, smallest: [Int32]? = nil) {
        self.horizontal = horizontal
        self.vertical = vertical
        self.smallest = smallest
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        if flags & 1 != 0 { horizontal = try reader.readInt32Array() }
        if flags & 2 != 0 { vertical = try reader.readInt32Array() }
        if flags & 4 != 0 { smallest = try reader.readInt32Array() }
        guard AndroidRelease.current >= .android12L else { return }
        if flags & 8 != 0 { screenLayoutSizes = try reader.readInt32Array() }
        isScreenLayoutLongSet = flags & 0x10 != 0
    }

    public func write(to parcel: inout Parcel) throws {
        var arrays = [horizontal, vertical, smallest]
        var flags: Int32 = 0
        if AndroidRelease.current >= .android12L {
            arrays.append(screenLayoutSizes)
            if isScreenLayoutLongSet { flags |= 0x10 }
        }
        for (bit, array) in arrays.enumerated() where array != nil { flags |= 1 << Int32(bit) }
        parcel.append(flags)
        for case let array? in arrays { parcel.appendInt32Array(array) }
    }
}
