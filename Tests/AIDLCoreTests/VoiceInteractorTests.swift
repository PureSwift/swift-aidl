@testable import AndroidFramework
import Binder
import Testing

/// `VoiceInteractor.Prompt` and `PickOptionRequest.Option`, as their Java
/// `writeToParcel` writes them.
@Suite struct VoiceInteractorTests {

    @Test func matchesJava() throws {
        let prompt = VoiceInteractor.Prompt(voicePrompts: ["Which one?", nil], visualPrompt: "Pick one")
        var expected = Parcel()
        expected.append(Int32(2))
        expected.append(Int32(1)); expected.appendString8("Which one?")
        expected.append(Int32(1)); expected.appendString8(nil)
        expected.append(Int32(1)); expected.appendString8("Pick one")
        var parcel = Parcel()
        try prompt.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try VoiceInteractor.Prompt(from: &reader) == prompt)
        #expect(reader.isAtEnd)
    }

    @Test func nullVoicePrompts() throws {
        let prompt = VoiceInteractor.Prompt(voicePrompts: nil, visualPrompt: nil)
        var expected = Parcel()
        expected.append(Int32(-1))
        expected.append(Int32(1)); expected.appendString8(nil)
        var parcel = Parcel()
        try prompt.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try VoiceInteractor.Prompt(from: &reader) == prompt)
    }

    @Test func singlePromptIsSpokenAndShown() {
        let prompt = VoiceInteractor.Prompt("Confirm?")
        #expect(prompt.voicePrompts == ["Confirm?"])
        #expect(prompt.visualPrompt == "Confirm?")
    }

    @Test func styledTextCannotBeRead() {
        var parcel = Parcel()
        parcel.append(Int32(1))
        parcel.append(Int32(0)); parcel.appendString8("styled")  // a Spanned prompt
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try VoiceInteractor.Prompt(from: &reader) }
    }

    @Test func optionMatchesJava() throws {
        let option = VoiceInteractor.PickOptionRequest.Option(
            label: "Red", index: 2, synonyms: ["crimson"], extras: Bundle(["k": .int(1)])
        )
        var expected = Parcel()
        expected.append(Int32(1)); expected.appendString8("Red")
        expected.append(Int32(2))
        expected.append(Int32(1)); expected.append(Int32(1)); expected.appendString8("crimson")
        try Bundle(["k": .int(1)]).write(to: &expected)
        var parcel = Parcel()
        try option.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try VoiceInteractor.PickOptionRequest.Option(from: &reader) == option)
        #expect(reader.isAtEnd)
    }

    @Test func optionWithoutSynonymsOrExtras() throws {
        let option = VoiceInteractor.PickOptionRequest.Option(label: nil, index: 0)
        var expected = Parcel()
        expected.append(Int32(1)); expected.appendString8(nil)
        expected.append(Int32(0)); expected.append(Int32(-1)); expected.append(Int32(-1))
        var parcel = Parcel()
        try option.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try VoiceInteractor.PickOptionRequest.Option(from: &reader) == option)
    }
}
