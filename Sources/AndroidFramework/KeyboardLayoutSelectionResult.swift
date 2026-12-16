import Binder

/// `android.hardware.input.KeyboardLayoutSelectionResult`: the layout that a
/// physical keyboard uses, and why.
///
/// Matches `KeyboardLayoutSelectionResult.writeToParcel`, unchanged from
/// Android 15, which added it, through 16: a bit for whether there is a layout,
/// the layout if so, and the reason.
public struct KeyboardLayoutSelectionResult: BinderParcelable, Hashable, Sendable {

    /// The layout, or `nil` for the default one.
    public var layoutDescriptor: String?

    /// `LAYOUT_SELECTION_CRITERIA_*`: unspecified (`0`), or chosen by the user
    /// (`1`), the device (`2`), the virtual keyboard (`3`) or as the default
    /// (`4`). Java fails on others.
    public var selectionCriteria: Int32

    public init(layoutDescriptor: String?, selectionCriteria: Int32) {
        self.layoutDescriptor = layoutDescriptor
        self.selectionCriteria = selectionCriteria
    }

    public init(from reader: inout Parcel.Reader) throws {
        let bits = try reader.readInt32()
        self.init(
            layoutDescriptor: bits & 0x1 == 0 ? nil : try reader.readString(),
            selectionCriteria: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(layoutDescriptor == nil ? 0 : 0x1))
        if let layoutDescriptor { parcel.append(layoutDescriptor) }
        parcel.append(selectionCriteria)
    }
}
