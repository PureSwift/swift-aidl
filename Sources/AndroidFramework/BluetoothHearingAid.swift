import Binder

/// A namespace for types nested in `android.bluetooth.BluetoothHearingAid`.
public enum BluetoothHearingAid {}

extension BluetoothHearingAid {

    /// `BluetoothHearingAid.AdvertisementServiceData`: what a hearing aid
    /// advertises about itself.
    ///
    /// Matches `AdvertisementServiceData.writeToParcel`, unchanged from Android
    /// 14, which added it, through 16.
    public struct AdvertisementServiceData: BinderParcelable, Hashable, Sendable {

        /// Bits: `1` for the right side, `2` for one of a pair, `4` for
        /// Coordinated Set support.
        public var capability: Int32

        /// The end of the ID that both of a pair have.
        public var truncatedHiSyncId: Int32

        public init(capability: Int32, truncatedHiSyncId: Int32) {
            self.capability = capability
            self.truncatedHiSyncId = truncatedHiSyncId
        }

        public init(from reader: inout Parcel.Reader) throws {
            capability = try reader.readInt32()
            truncatedHiSyncId = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(capability)
            parcel.append(truncatedHiSyncId)
        }
    }
}
