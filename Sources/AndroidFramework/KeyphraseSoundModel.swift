import Binder

extension SoundTrigger {

    /// `SoundTrigger.Keyphrase`: a phrase to listen for, such as "Hey
    /// Android".
    ///
    /// Matches `Keyphrase.writeToParcel`, unchanged from Android 11 through
    /// 16: the id and modes as `int32`s, the language tag and text as strings,
    /// then the user count twice, as `writeIntArray` writes its own, and each
    /// user; `-1` for no users.
    public struct Keyphrase: BinderParcelable, Hashable, Sendable {

        public var id: Int32

        /// `RECOGNITION_MODE_*` bits, such as `RECOGNITION_MODE_VOICE_TRIGGER`
        /// (`1`).
        public var recognitionModes: Int32

        /// A BCP 47 tag, such as `"en-US"`.
        public var locale: String?
        public var text: String?

        /// The users it is enrolled for.
        public var users: [Int32]?

        public init(id: Int32, recognitionModes: Int32, locale: String?, text: String?, users: [Int32]? = nil) {
            self.id = id
            self.recognitionModes = recognitionModes
            self.locale = locale
            self.text = text
            self.users = users
        }

        public init(from reader: inout Parcel.Reader) throws {
            id = try reader.readInt32()
            recognitionModes = try reader.readInt32()
            locale = try reader.readString()
            text = try reader.readString()
            let count = try reader.readInt32()
            guard count >= 0 else { return }
            guard let users = try reader.readInt32Array(), users.count == count else {
                throw ParcelError.invalidLength(count)
            }
            self.users = users
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            parcel.append(recognitionModes)
            parcel.appendOptionalString(locale)
            parcel.appendOptionalString(text)
            if let users { parcel.append(Int32(users.count)) }
            parcel.appendInt32Array(users)
        }
    }

    /// `SoundTrigger.KeyphraseSoundModel`: a sound model for keyphrases.
    ///
    /// Matches `KeyphraseSoundModel.writeToParcel`, unchanged from Android 11
    /// through 16: the UUIDs as for ``GenericSoundModel``, then, unlike it,
    /// the version as an `int32` before the data as a blob, then the
    /// keyphrases with `writeTypedArray`.
    public struct KeyphraseSoundModel: BinderParcelable, Hashable, Sendable {

        /// The model's id.
        public var uuid: ParcelUuid

        /// The id of the vendor's engine for the model, if any.
        public var vendorUuid: ParcelUuid?

        /// The opaque model data.
        public var data: [UInt8]
        public var keyphrases: [Keyphrase]
        public var version: Int32

        public init(
            uuid: ParcelUuid, vendorUuid: ParcelUuid? = nil, data: [UInt8], keyphrases: [Keyphrase], version: Int32 = -1
        ) {
            self.uuid = uuid
            self.vendorUuid = vendorUuid
            self.data = data
            self.keyphrases = keyphrases
            self.version = version
        }

        public init(from reader: inout Parcel.Reader) throws {
            (uuid, vendorUuid) = try reader.readSoundModelUuids()
            version = try reader.readInt32()
            data = try reader.readBlob()
            keyphrases = try reader.readTypedArray(Keyphrase.self) ?? []
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendSoundModelUuids(uuid, vendor: vendorUuid)
            parcel.append(version)
            parcel.appendBlob(data)
            try parcel.appendTypedArray(keyphrases)
        }
    }
}
