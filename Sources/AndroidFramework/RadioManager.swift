import Binder

/// `android.hardware.radio.RadioManager`, the namespace for its parcelable
/// types.
public enum RadioManager {}

extension RadioManager {

    /// A broadcast radio band, as `RadioManager.BAND_*`.
    public struct Band: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let am = Self(rawValue: 0)
        public static let fm = Self(rawValue: 1)
        public static let fmHD = Self(rawValue: 2)
        public static let amHD = Self(rawValue: 3)

        public var isFM: Bool { self == .fm || self == .fmHD }
        public var isAM: Bool { self == .am || self == .amHD }
    }

    /// `RadioManager.BandDescriptor`'s fields: a band's region, type, limits
    /// and channel spacing, each an `int32`.
    public struct BandDescriptor: Hashable, Sendable {
        public var region: Int32
        public var type: Band
        public var lowerLimit: Int32
        public var upperLimit: Int32
        public var spacing: Int32

        public init(region: Int32, type: Band, lowerLimit: Int32, upperLimit: Int32, spacing: Int32) {
            self.region = region
            self.type = type
            self.lowerLimit = lowerLimit
            self.upperLimit = upperLimit
            self.spacing = spacing
        }

        init(from reader: inout Parcel.Reader) throws {
            self.init(
                region: try reader.readInt32(), type: Band(rawValue: try reader.readInt32()),
                lowerLimit: try reader.readInt32(), upperLimit: try reader.readInt32(), spacing: try reader.readInt32()
            )
        }

        func write(to parcel: inout Parcel) {
            parcel.append(region)
            parcel.append(type.rawValue)
            parcel.append(lowerLimit)
            parcel.append(upperLimit)
            parcel.append(spacing)
        }
    }

    /// `RadioManager.BandConfig`: a tuner's band configuration, an FM or an
    /// AM one.
    ///
    /// Matches `BandConfig.CREATOR`, unchanged from Android 11 through 16:
    /// the band descriptor, whose type picks the subclass, then the
    /// subclass's flags, each written as an `int32` that is `1` when set.
    /// `FmBandConfig` writes stereo, RDS, traffic announcement, alternate
    /// frequency and emergency announcement; `AmBandConfig` writes stereo.
    public enum BandConfig: BinderParcelable, Hashable, Sendable {
        case fm(FmBandConfig)
        case am(AmBandConfig)

        /// The band descriptor of either configuration.
        public var descriptor: BandDescriptor {
            switch self {
            case let .fm(config): config.descriptor
            case let .am(config): config.descriptor
            }
        }

        public init(from reader: inout Parcel.Reader) throws {
            let descriptor = try BandDescriptor(from: &reader)
            if descriptor.type.isFM {
                self = .fm(FmBandConfig(
                    descriptor: descriptor, stereo: try reader.readByteFlag(), rds: try reader.readByteFlag(),
                    trafficAnnouncement: try reader.readByteFlag(), alternateFrequency: try reader.readByteFlag(),
                    emergencyAnnouncement: try reader.readByteFlag()
                ))
            } else if descriptor.type.isAM {
                self = .am(AmBandConfig(descriptor: descriptor, stereo: try reader.readByteFlag()))
            } else {
                throw RadioManagerError.unsupportedBand(descriptor.type.rawValue)
            }
        }

        public func write(to parcel: inout Parcel) throws {
            switch self {
            case let .fm(config):
                guard config.descriptor.type.isFM else {
                    throw RadioManagerError.unsupportedBand(config.descriptor.type.rawValue)
                }
                config.descriptor.write(to: &parcel)
                for flag in [
                    config.stereo, config.rds, config.trafficAnnouncement,
                    config.alternateFrequency, config.emergencyAnnouncement,
                ] {
                    parcel.append(Int32(flag ? 1 : 0))
                }
            case let .am(config):
                guard config.descriptor.type.isAM else {
                    throw RadioManagerError.unsupportedBand(config.descriptor.type.rawValue)
                }
                config.descriptor.write(to: &parcel)
                parcel.append(Int32(config.stereo ? 1 : 0))
            }
        }
    }

    /// `RadioManager.FmBandConfig`: an FM band and its features.
    public struct FmBandConfig: Hashable, Sendable {
        /// The band; its type must be ``Band/fm`` or ``Band/fmHD``.
        public var descriptor: BandDescriptor
        public var stereo: Bool
        public var rds: Bool
        public var trafficAnnouncement: Bool
        public var alternateFrequency: Bool
        public var emergencyAnnouncement: Bool

        public init(
            descriptor: BandDescriptor, stereo: Bool, rds: Bool, trafficAnnouncement: Bool,
            alternateFrequency: Bool, emergencyAnnouncement: Bool
        ) {
            self.descriptor = descriptor
            self.stereo = stereo
            self.rds = rds
            self.trafficAnnouncement = trafficAnnouncement
            self.alternateFrequency = alternateFrequency
            self.emergencyAnnouncement = emergencyAnnouncement
        }
    }

    /// `RadioManager.AmBandConfig`: an AM band and whether it is stereo.
    public struct AmBandConfig: Hashable, Sendable {
        /// The band; its type must be ``Band/am`` or ``Band/amHD``.
        public var descriptor: BandDescriptor
        public var stereo: Bool

        public init(descriptor: BandDescriptor, stereo: Bool) {
            self.descriptor = descriptor
            self.stereo = stereo
        }
    }
}

/// A ``RadioManager/BandConfig`` that cannot be read or written.
public enum RadioManagerError: Error, Equatable, Sendable {
    /// The band type is not AM or FM, or does not match the configuration.
    case unsupportedBand(Int32)
}

private extension Parcel.Reader {
    /// A Java `readByte() == 1`: an `int32` that is set only when it is `1`.
    mutating func readByteFlag() throws -> Bool {
        try readInt32() == 1
    }
}
