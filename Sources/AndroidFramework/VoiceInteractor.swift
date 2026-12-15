import Binder

/// `android.app.VoiceInteractor`, the namespace for its parcelable types.
public enum VoiceInteractor {}

extension VoiceInteractor {

    /// `VoiceInteractor.Prompt`: what a voice interaction asks the user,
    /// spoken and shown.
    ///
    /// Matches `Prompt.writeToParcel`, unchanged from Android 11 through 16:
    /// the voice prompts as a `CharSequence` array (a count, `-1` for null,
    /// then each), then the visual prompt as a `CharSequence`.
    public struct Prompt: BinderParcelable, Hashable, Sendable {

        /// Alternatives to speak; the assistant picks one.
        public var voicePrompts: [CharSequence?]?

        /// Text to show.
        public var visualPrompt: CharSequence?

        public init(voicePrompts: [CharSequence?]?, visualPrompt: CharSequence?) {
            self.voicePrompts = voicePrompts
            self.visualPrompt = visualPrompt
        }

        /// One prompt, spoken and shown.
        public init(_ prompt: CharSequence) {
            self.init(voicePrompts: [prompt], visualPrompt: prompt)
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                voicePrompts: try reader.readArray { try $0.readCharSequence() },
                visualPrompt: try reader.readCharSequence()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendCharSequenceArray(voicePrompts)
            try parcel.appendCharSequence(visualPrompt)
        }
    }
}

extension VoiceInteractor {

    /// `VoiceInteractor.PickOptionRequest`, the namespace for ``Option``.
    public enum PickOptionRequest {}
}

extension VoiceInteractor.PickOptionRequest {

    /// `VoiceInteractor.PickOptionRequest.Option`: one choice the user can
    /// pick by voice.
    ///
    /// Matches `Option.writeToParcel`, unchanged from Android 11 through 16:
    /// the label as a `CharSequence`, the index, the synonyms as a
    /// `CharSequence` list (a count, `-1` for null, then each), and the extras
    /// as a `Bundle`, `-1` for none.
    public struct Option: BinderParcelable, Equatable, Sendable {

        public var label: CharSequence?

        /// The app's own index for the option, sent back when it is picked.
        public var index: Int32

        /// Other names the user may say for it.
        public var synonyms: [CharSequence?]?
        public var extras: Bundle?

        public init(label: CharSequence?, index: Int32, synonyms: [CharSequence?]? = nil, extras: Bundle? = nil) {
            self.label = label
            self.index = index
            self.synonyms = synonyms
            self.extras = extras
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                label: try reader.readCharSequence(),
                index: try reader.readInt32(),
                synonyms: try reader.readArray { try $0.readCharSequence() },
                extras: try reader.readOptionalBundle()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendCharSequence(label)
            parcel.append(index)
            try parcel.appendCharSequenceArray(synonyms)
            if let extras { try extras.write(to: &parcel) } else { parcel.append(Int32(-1)) }
        }
    }
}
