@testable import AndroidFramework
import Binder
import Foundation
import Testing

// Foundation has both names too.
private typealias Notification = AndroidFramework.Notification
private typealias Bundle = AndroidFramework.Bundle

/// Values that can contain their own kind, which a sender can nest as deeply as
/// a parcel has room for.
@Suite struct NestingTests {

    /// Run `body` for a release on a thread with the 512 KB stack that
    /// secondary threads have. Overflowing it ends the test process.
    private func onSmallStack(_ release: AndroidRelease, _ body: @escaping @Sendable () -> Void) {
        let done = DispatchSemaphore(value: 0)
        let thread = Thread {
            AndroidRelease.$scoped.withValue(release) { body() }
            done.signal()
        }
        thread.stackSize = 512 * 1024
        thread.start()
        done.wait()
    }

    /// Wrap `leaf` in itself until it cannot be read, then check that the
    /// deepest value that can be read survives, and that one more level throws.
    ///
    /// - Parameters:
    ///   - cost: How much of the limit each level takes.
    ///   - leafCost: How much of it the values inside `leaf` take.
    private func check<T: BinderParcelable & Equatable & Sendable>(
        _ leaf: T, on releases: [AndroidRelease] = AndroidRelease.allCases, cost: Int = 1,
        leafCost: Int = 0,
        sourceLocation: SourceLocation = #_sourceLocation, wrap: @escaping @Sendable (T) throws -> T
    ) {
        for release in releases {
            onSmallStack(release) {
                do {
                    var value = leaf
                    for _ in 0 ..< (ParcelNestingError.limit - 1 - leafCost) / cost { value = try wrap(value) }
                    var parcel = Parcel()
                    try value.write(to: &parcel)
                    var reader = parcel.reader()
                    let read = try T(from: &reader)
                    #expect(read == value, "\(release)", sourceLocation: sourceLocation)
                    #expect(reader.isAtEnd, "\(release)", sourceLocation: sourceLocation)

                    var deeper = Parcel()
                    try wrap(value).write(to: &deeper)
                    var other = deeper.reader()
                    #expect(throws: ParcelNestingError(), "\(release)", sourceLocation: sourceLocation) {
                        try T(from: &other)
                    }
                } catch {
                    Issue.record(error, "\(release)", sourceLocation: sourceLocation)
                }
            }
        }
    }

    private static let before13 = AndroidRelease.allCases.filter { $0 < .android13 }

    /// Java refuses to write rotations of rotations, but reads them.
    @Test func layoutParams() {
        var leaf = WindowManager.LayoutParams()
        leaf.title = "leaf"
        check(leaf, on: AndroidRelease.allCases.filter { $0 >= .android13 }) { inner in
            var params = WindowManager.LayoutParams()
            params.paramsForRotation = [nil, inner]
            return params
        }
    }

    @Test func bundles() {
        let target = BinderStub(descriptor: "b")
        check(Bundle(["b": .binder(target), "s": .string("x")])) { Bundle(["a": .int(1), "b": .bundle($0)]) }
        check(PersistableBundle(["s": .string("x")])) { PersistableBundle(["p": .persistableBundle(Bundle($0.values))]) }
    }

    @Test func slices() {
        let intent = PendingIntent(target: BinderStub(descriptor: "b"))
        check(Slice(uri: "leaf", spec: nil, items: [Slice.Item(.int(1))])) {
            Slice(uri: "slice", spec: nil, items: [Slice.Item(.slice($0))])
        }
        check(Slice(uri: "leaf", spec: nil)) {
            Slice(uri: "action", spec: nil, items: [Slice.Item(.action(intent, $0))])
        }
    }

    /// A suggestion's tooltip is another suggestion. Each has a style bundle,
    /// one level further in.
    @Test func inlineSuggestions() {
        let spec = InlinePresentationSpec(minimumWidth: 1, minimumHeight: 2, maximumWidth: 3, maximumHeight: 4)
        check(
            InlineSuggestion(info: InlineSuggestionInfo(presentationSpec: spec)),
            on: AndroidRelease.allCases.filter { $0 >= .android12 }, leafCost: 1
        ) {
            InlineSuggestion(info: InlineSuggestionInfo(presentationSpec: spec, tooltip: $0))
        }
    }

    /// Before Android 13, a bundle's contents are read to find where they end,
    /// through any type they can hold.
    @Test func valuesWithoutLengths() {
        check(Bundle(["i": .int(1)]), on: Self.before13, cost: 2) { bundle in
            var list = Parcel()
            list.append(Int32(1))
            try Bundle.Value.bundle(bundle).write(to: &list)
            return Bundle(["l": .lengthPrefixed(type: 11, bytes: list.bytes)])
        }
        check(Bundle(["i": .int(1)]), on: Self.before13, cost: 2) { bundle in
            var input = RemoteInput(resultKey: "r")
            input.extras = bundle
            var action = Notification.Action(title: "t", intent: nil)
            action.remoteInputs = [input]
            return Bundle(["a": try Bundle.Value(parcelable: action)])
        }
    }

    /// The limit is shared by the types, not counted for each.
    @Test func mixedTypes() {
        for release in Self.before13 {
            onSmallStack(release) {
                do {
                    var bundle = Bundle(["i": .int(1)])
                    for _ in 0 ..< ParcelNestingError.limit / 3 + 1 {
                        bundle = Bundle(["i": try Bundle.Value(parcelable: Intent(action: "a", extras: bundle))])
                    }
                    var parcel = Parcel()
                    try bundle.write(to: &parcel)
                    var reader = parcel.reader()
                    #expect(throws: ParcelNestingError()) { try Bundle(from: &reader) }
                } catch {
                    Issue.record(error)
                }
            }
        }
    }

    @Test func intents() {
        check(Intent(action: "a")) { Intent(action: "a", selector: $0) }
        check(Intent(action: "a"), on: AndroidRelease.allCases.filter { $0 >= .android13 }) {
            Intent(action: "a", originalIntent: $0)
        }
        check(Intent(action: "a")) { intent in
            let description = ClipDescription(label: "l", mimeTypes: [])
            return Intent(action: "a", clipData: ClipData(
                description: description, items: [ClipData.Item(text: "t", intent: intent)]
            ))
        }
    }

    @Test func notifications() {
        // Extras would take a level of their own.
        check(Notification()) { notification in
            var outer = Notification()
            outer.extras = nil
            outer.publicVersion = notification
            outer.publicVersion?.extras = nil
            return outer
        }
    }

    /// Extras nested too deeply are kept as bytes, like others that cannot be
    /// decoded, so the notification can still be read.
    @Test(arguments: AndroidRelease.allCases)
    func notificationsWithNestedExtras(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var notification = Notification(channelId: "c")
            notification.extras = (0 ..< 40).reduce(Bundle(["i": .int(1)])) { bundle, _ in Bundle(["b": .bundle(bundle)]) }
            var parcel = Parcel()
            try notification.write(to: &parcel)
            var reader = parcel.reader()
            let read = try Notification(from: &reader)
            #expect(read.extras == nil)
            #expect(read.undecodedExtras != nil)
            #expect(read.channelId == "c")
            #expect(reader.isAtEnd)
        }
    }

    @Test func remoteViews() {
        let leaf = RemoteViews(application: ApplicationInfo(), layoutId: 1)
        check(leaf) { RemoteViews(application: ApplicationInfo(), layoutId: 1, actions: [.addViews(viewId: 1, $0)]) }
        check(leaf) { RemoteViews(.orientations(landscape: $0, portrait: leaf)) }
        check(leaf, on: AndroidRelease.allCases.filter { $0 >= .android12 }) { views in
            let items = RemoteViews.RemoteCollectionItems([.init(id: 1, views: views)])
            return RemoteViews(application: ApplicationInfo(), layoutId: 1, actions: [
                .setCollection(viewId: 1, source: .items(items)),
            ])
        }
        check(leaf, on: AndroidRelease.allCases.filter { $0 < .android15 }) {
            RemoteViews(application: ApplicationInfo(), layoutId: 1, actions: [
                .setAdapterList(viewId: 1, viewTypeCount: 1, [$0]),
            ])
        }
    }

    @Test func otherTypes() {
        check(AttributionSource(pid: 1)) { AttributionSource(pid: 2, next: [$0]) }
        check(HealthStats(dataType: "t")) { HealthStats(dataType: "t", stats: [1: ["n": $0]]) }
        let image = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([1, 2, 3, 4]))
        // The outermost bitmap takes no level, only those in gain maps.
        var mapped = image
        mapped.gainmap = Gainmap(contents: image)
        check(mapped, on: AndroidRelease.allCases.filter { $0 >= .android14 }) {
            var bitmap = image
            bitmap.gainmap = Gainmap(contents: $0)
            return bitmap
        }
    }

    /// Text whose spoken replacement is text.
    @Test func styledText() {
        // The outermost text takes no level.
        check(CharSequence("a", spans: [.init(.accessibilityReplacement("b"), start: 0, end: 1)])) {
            CharSequence("a", spans: [.init(.accessibilityReplacement($0), start: 0, end: 1)])
        }
        check(CharSequence("a", spans: [.init(.textToSpeech(type: "t", arguments: PersistableBundle(["k": .int(1)])), start: 0, end: 1)])) {
            let arguments = PersistableBundle(["k": .charSequence($0)])
            return CharSequence("a", spans: [.init(.textToSpeech(type: "t", arguments: arguments), start: 0, end: 1)])
        }
    }

    @Test func errorCauses() throws {
        typealias RemoteError = AndroidFuture.RemoteError
        func chain(_ count: Int) -> RemoteError {
            (1 ..< count).reduce(RemoteError(className: "E", message: nil)) { cause, _ in
                RemoteError(className: "E", message: nil, cause: cause)
            }
        }
        // Reading the absent cause of the last error takes a level.
        var allowed = Parcel()
        RemoteError.write(chain(ParcelNestingError.limit), to: &allowed)
        var reader = allowed.reader()
        #expect(try RemoteError.read(from: &reader) != nil)
        var tooDeep = Parcel()
        RemoteError.write(chain(ParcelNestingError.limit + 1), to: &tooDeep)
        var other = tooDeep.reader()
        #expect(throws: ParcelNestingError()) { try RemoteError.read(from: &other) }
    }

    /// 72 KB that used to crash the process reading it.
    @Test(arguments: AndroidRelease.allCases)
    func thousandsOfBundles(release: AndroidRelease) {
        onSmallStack(release) {
            let levels = 3000, size = 24
            var parcel = Parcel()
            for level in 0 ..< levels {
                parcel.append(Int32((levels - level) * size - 4))
                parcel.append(Bundle.magic)
                parcel.append(Int32(1)); parcel.append(""); parcel.append(Int32(3))
            }
            parcel.append(Int32(0))
            var reader = parcel.reader()
            #expect(throws: ParcelNestingError()) { try Bundle(from: &reader) }
        }
    }
}
