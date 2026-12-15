import Binder

/// `android.hardware.radio.ProgramSelector`: what identifies a radio station.
///
/// Matches `ProgramSelector.writeToParcel`, unchanged from Android 11 through
/// 16: the type as an `int32`, the primary identifier with
/// `writeTypedObject`, the others with `writeTypedArray`, then the vendor ids
/// with `writeLongArray`.
public struct ProgramSelector: BinderParcelable, Hashable, Sendable {

    /// `ProgramSelector.Identifier`: one way to identify a station, such as
    /// its frequency. Its type is an `int32` and its value an `int64`.
    public struct Identifier: BinderParcelable, Hashable, Sendable {

        /// `IDENTIFIER_TYPE_*`, such as `IDENTIFIER_TYPE_AMFM_FREQUENCY`
        /// (`1`).
        public var type: Int32

        /// What it means depends on the type, such as kHz for a frequency.
        public var value: Int64

        public init(type: Int32, value: Int64) {
            self.type = type
            self.value = value
        }

        public init(from reader: inout Parcel.Reader) throws {
            type = try reader.readInt32()
            value = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(type)
            parcel.append(value)
        }
    }

    /// `PROGRAM_TYPE_*`, such as `PROGRAM_TYPE_FM` (`2`). Deprecated in favor
    /// of the type of ``primaryId``.
    public var programType: Int32

    /// Java does not allow nil.
    public var primaryId: Identifier?
    public var secondaryIds: [Identifier]
    public var vendorIds: [Int64]

    public init(
        programType: Int32, primaryId: Identifier?, secondaryIds: [Identifier] = [], vendorIds: [Int64] = []
    ) {
        self.programType = programType
        self.primaryId = primaryId
        self.secondaryIds = secondaryIds
        self.vendorIds = vendorIds
    }

    public init(from reader: inout Parcel.Reader) throws {
        programType = try reader.readInt32()
        primaryId = try reader.readPresent(Identifier.self)
        secondaryIds = try reader.readTypedArray(Identifier.self) ?? []
        vendorIds = try reader.readInt64Array() ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(programType)
        try parcel.appendPresent(primaryId)
        try parcel.appendTypedArray(secondaryIds)
        parcel.appendInt64Array(vendorIds)
    }
}
