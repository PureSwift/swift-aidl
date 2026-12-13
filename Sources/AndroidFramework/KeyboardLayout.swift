import Binder

/// `android.hardware.input.KeyboardLayout`: a keyboard layout an app
/// provides.
///
/// Matches `KeyboardLayout.writeToParcel` for ``AndroidRelease/current``:
/// the descriptor, label and collection as strings, the priority as an
/// `int32`, the locales as ``LocaleList`` writes them, from Android 14 the
/// layout type as an `int32`, then the vendor and product ids as `int32`s.
public struct KeyboardLayout: BinderParcelable, Hashable, Sendable {

    /// Identifies the layout to `InputManager`.
    public var descriptor: String?
    public var label: String?

    /// The label of the receiver or app that provides the layout.
    public var collection: String?
    public var priority: Int32
    public var locales: LocaleList

    /// The `LayoutType` value: `0` undefined, then QWERTY, QWERTZ, AZERTY,
    /// Dvorak, Colemak, Workman, Turkish Q, Turkish F and extended. Not
    /// written before Android 14.
    public var layoutType: Int32

    /// The vendor id of the device the layout is for, or `-1` for any.
    public var vendorId: Int32

    /// The product id of the device the layout is for, or `-1` for any.
    public var productId: Int32

    public init(
        descriptor: String?, label: String?, collection: String?, priority: Int32 = 0,
        locales: LocaleList = LocaleList(""), layoutType: Int32 = 0, vendorId: Int32 = -1, productId: Int32 = -1
    ) {
        self.descriptor = descriptor
        self.label = label
        self.collection = collection
        self.priority = priority
        self.locales = locales
        self.layoutType = layoutType
        self.vendorId = vendorId
        self.productId = productId
    }

    public init(from reader: inout Parcel.Reader) throws {
        descriptor = try reader.readString()
        label = try reader.readString()
        collection = try reader.readString()
        priority = try reader.readInt32()
        locales = try LocaleList(from: &reader)
        layoutType = AndroidRelease.current >= .android14 ? try reader.readInt32() : 0
        vendorId = try reader.readInt32()
        productId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(descriptor)
        parcel.appendOptionalString(label)
        parcel.appendOptionalString(collection)
        parcel.append(priority)
        try locales.write(to: &parcel)
        if AndroidRelease.current >= .android14 { parcel.append(layoutType) }
        parcel.append(vendorId)
        parcel.append(productId)
    }
}
