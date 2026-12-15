@testable import AndroidFramework
import Binder
import Testing

/// `RemoteViews`, as its Java `writeToParcel` lays it out.
@Suite struct RemoteViewsTests {

    typealias Action = RemoteViews.Action
    typealias Items = RemoteViews.RemoteCollectionItems

    private let intent = PendingIntent(target: BinderStub(descriptor: "intent"))
    private let icon = Icon(.resource(packageName: "com.example", id: 7))
    private let red = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([255, 0, 0, 255]))
    private let blue = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([0, 0, 255, 255]))
    private let colors = ColorStateList(color: -1)

    private var application: ApplicationInfo {
        var application = ApplicationInfo()
        application.item.packageName = "com.example"
        return application
    }

    private func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel(), other = Parcel()
            try value.write(to: &parcel)
            try expected(&other)
            #expect(parcel == other, "\(release)", sourceLocation: sourceLocation)
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(release)", sourceLocation: sourceLocation)
            #expect(reader.isAtEnd, sourceLocation: sourceLocation)
        }
    }

    private func ints(_ values: Int32...) -> (inout Parcel) -> Void {
        { parcel in for value in values { parcel.append(value) } }
    }

    // MARK: Expected layouts

    /// The mode and what only the outermost views have.
    private func appendRoot(
        _ mode: Int32, bitmaps: [Bitmap] = [], to parcel: inout Parcel, _ release: AndroidRelease
    ) throws {
        parcel.append(mode)
        parcel.append(Int32(bitmaps.count))
        for bitmap in bitmaps { parcel.append(Int32(1)); try bitmap.write(to: &parcel) }
        if release >= .android15 { parcel.append(Int32(0)) }  // collection cache
    }

    /// The application as first written: its fields behind a squashing marker,
    /// and a presence marker except on 13 and 14. Returns the position of the
    /// fields.
    @discardableResult
    private func appendApplication(to parcel: inout Parcel, _ release: AndroidRelease) throws -> Int {
        if release < .android13 || release >= .android15 { parcel.append(Int32(1)) }
        let position = parcel.bytes.count + 4
        try application.write(to: &parcel)
        return position
    }

    /// The application as nested views refer to it.
    private func appendRepeatedApplication(_ first: Int, to parcel: inout Parcel, _ release: AndroidRelease) {
        if release < .android13 {
            parcel.append(Int32(0))
            return
        }
        if release >= .android15 { parcel.append(Int32(1)) }
        parcel.append(Int32(parcel.bytes.count - first + 4))
    }

    /// From the ideal size to the light layout.
    private func appendLayout(
        _ layoutId: Int32, size: (Float, Float)? = nil, to parcel: inout Parcel, _ release: AndroidRelease
    ) {
        if release >= .android12 {
            if let size {
                parcel.append(Int32(1)); parcel.appendFloat(size.0); parcel.appendFloat(size.1)
            } else {
                parcel.append(Int32(0))
            }
        }
        parcel.append(layoutId)
        if release >= .android12 { parcel.append(Int32(-1)) }
        parcel.append(Int32(0))
    }

    private func appendEnd(to parcel: inout Parcel, _ release: AndroidRelease) {
        parcel.append(Int32(0))
        if release >= .android12 { parcel.append(Int64(-1)) }
        if release >= .android15 { parcel.append(Int32(0)) }
    }

    // MARK: Layouts

    @Test(arguments: AndroidRelease.allCases)
    func layoutMatchesJava(release: AndroidRelease) throws {
        var layout = RemoteViews.Layout(application: application, layoutId: 5)
        layout.lightBackgroundLayoutId = 6
        if release >= .android12 { layout.viewId = 8 }
        var views = RemoteViews(.layout(layout))
        views.applyFlags = 4
        if release >= .android12 { views.providerInstanceId = 99 }
        if release >= .android15 { views.hasDrawInstructions = true }
        try check(views, on: release) { parcel in
            try appendRoot(0, to: &parcel, release)
            try appendApplication(to: &parcel, release)
            if release >= .android12 { parcel.append(Int32(0)) }
            parcel.append(Int32(5))
            if release >= .android12 { parcel.append(Int32(8)) }
            parcel.append(Int32(6))
            parcel.append(Int32(0))  // no actions
            parcel.append(Int32(4))
            if release >= .android12 { parcel.append(Int64(99)) }
            if release >= .android15 { parcel.append(Int32(1)) }
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func orientationsMatchJava(release: AndroidRelease) throws {
        let views = RemoteViews(.orientations(
            landscape: RemoteViews(application: application, layoutId: 1),
            portrait: RemoteViews(application: application, layoutId: 2)
        ))
        try check(views, on: release) { parcel in
            try appendRoot(1, to: &parcel, release)
            parcel.append(Int32(0))
            let first = try appendApplication(to: &parcel, release)
            appendLayout(1, to: &parcel, release)
            parcel.append(Int32(0)); appendEnd(to: &parcel, release)
            parcel.append(Int32(0))
            appendRepeatedApplication(first, to: &parcel, release)
            appendLayout(2, to: &parcel, release)
            parcel.append(Int32(0)); appendEnd(to: &parcel, release)
            appendEnd(to: &parcel, release)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func sizesMatchJava(release: AndroidRelease) throws {
        func sized(_ layoutId: Int32, _ width: Float) -> RemoteViews {
            var layout = RemoteViews.Layout(application: application, layoutId: layoutId)
            layout.idealSize = RemoteViews.Size(width: width, height: 50)
            return RemoteViews(.layout(layout))
        }
        let views = RemoteViews(.sizes([sized(1, 200), sized(2, 100)]))
        guard release >= .android12 else {
            AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel()
                #expect(throws: RemoteViewsError.unsupportedMode(2)) { try views.write(to: &parcel) }
            }
            return
        }
        try check(views, on: release) { parcel in
            try appendRoot(2, to: &parcel, release)
            parcel.append(Int32(2))
            parcel.append(Int32(0))
            let first = try appendApplication(to: &parcel, release)
            appendLayout(1, size: (200, 50), to: &parcel, release)
            parcel.append(Int32(0)); appendEnd(to: &parcel, release)
            parcel.append(Int32(0))
            appendRepeatedApplication(first, to: &parcel, release)
            appendLayout(2, size: (100, 50), to: &parcel, release)
            parcel.append(Int32(0)); appendEnd(to: &parcel, release)
            appendEnd(to: &parcel, release)
        }
    }

    /// Nested views put their bitmaps in the outermost ones, each once.
    @Test(arguments: AndroidRelease.allCases)
    func nestedViewsMatchJava(release: AndroidRelease) throws {
        let nested = RemoteViews(application: application, layoutId: 2, actions: [
            .setBitmap(viewId: 3, method: "setImageBitmap", blue),
            .setBitmap(viewId: 4, method: "setImageBitmap", red),
        ])
        let views = RemoteViews(application: application, layoutId: 1, actions: [
            .setBitmap(viewId: 1, method: "setImageBitmap", red),
            .addViews(viewId: 2, index: 0, stableId: release >= .android12 ? 70 : -1, nested),
            .setBitmap(viewId: 5, method: "setImageBitmap", nil),
        ])
        func appendBitmap(_ viewId: Int32, _ index: Int32, to parcel: inout Parcel) {
            parcel.append(Int32(12)); parcel.append(viewId)
            parcel.appendString8("setImageBitmap"); parcel.append(index)
        }
        try check(views, on: release) { parcel in
            try appendRoot(0, bitmaps: [red, blue], to: &parcel, release)
            let first = try appendApplication(to: &parcel, release)
            appendLayout(1, to: &parcel, release)
            parcel.append(Int32(3))
            appendBitmap(1, 0, to: &parcel)
            parcel.append(Int32(4)); parcel.append(Int32(2)); parcel.append(Int32(0))
            if release >= .android12 { parcel.append(Int32(70)) }
            parcel.append(Int32(0))
            appendRepeatedApplication(first, to: &parcel, release)
            appendLayout(2, to: &parcel, release)
            parcel.append(Int32(2))
            appendBitmap(3, 1, to: &parcel)
            appendBitmap(4, 0, to: &parcel)
            appendEnd(to: &parcel, release)
            appendBitmap(5, -1, to: &parcel)
            appendEnd(to: &parcel, release)
        }
    }

    // MARK: Actions

    private struct Expectation {
        var tag: Int32
        var action: Action
        var releases: (AndroidRelease) -> Bool = { _ in true }
        var fields: (inout Parcel, AndroidRelease) throws -> Void

        init(
            _ tag: Int32, _ action: Action, on releases: @escaping (AndroidRelease) -> Bool = { _ in true },
            fields: @escaping (inout Parcel, AndroidRelease) throws -> Void
        ) {
            self.tag = tag
            self.action = action
            self.releases = releases
            self.fields = fields
        }

        init(
            _ tag: Int32, _ action: Action, on releases: @escaping (AndroidRelease) -> Bool = { _ in true },
            _ values: Int32...
        ) {
            self.init(tag, action, on: releases) { parcel, _ in for value in values { parcel.append(value) } }
        }
    }

    private var expectations: [Expectation] {
        let from12: (AndroidRelease) -> Bool = { $0 >= .android12 }
        let from15: (AndroidRelease) -> Bool = { $0 >= .android15 }
        let to14: (AndroidRelease) -> Bool = { $0 < .android15 }
        let service = Intent(action: "service")
        var click = RemoteViews.Response(pendingIntent: intent)
        click.sharedViewIds = [4]
        click.sharedElementNames = ["name"]
        let light = colors, dark = ColorStateList(color: 1)
        return [
            Expectation(1, .setOnClickResponse(viewId: 9, click)) { parcel, release in
                parcel.append(Int32(9)); parcel.appendStrongBinder(intent.target)
                if release >= .android15 { parcel.append(Int32(0)) }
                if release >= .android12 { parcel.append(Int32(0)) }
                parcel.append(Int32(1)); parcel.append(Int32(4))
                parcel.append(Int32(1)); parcel.append("name")
            },
            Expectation(1, .setOnClickResponse(viewId: 9, RemoteViews.Response(fillIntent: service))) { parcel, release in
                parcel.append(Int32(9)); parcel.appendStrongBinder(nil)
                if release >= .android15 { parcel.append(Int32(1)) }
                parcel.append(Int32(1)); try service.write(to: &parcel)
                if release >= .android12 { parcel.append(Int32(0)) }
                parcel.append(Int32(-1)); parcel.append(Int32(-1))
            },
            Expectation(3, .setDrawableTint(viewId: 9, background: true, color: -1, mode: 5), 9, 1, -1, 5),
            Expectation(5, .navigate(viewId: 9, toNext: true), 9, 1),
            Expectation(6, .setEmptyView(viewId: 9, emptyViewId: 10), 9, 10),
            Expectation(7, .removeViews(viewId: 9), 9, -2),
            Expectation(8, .setPendingIntentTemplate(viewId: 9, intent)) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendStrongBinder(intent.target)
            },
            Expectation(10, .setAdapterService(viewId: 9, service)) { parcel, _ in
                parcel.append(Int32(9)); parcel.append(Int32(1)); try service.write(to: &parcel)
            },
            Expectation(
                11, .setTextDrawables(viewId: 9, isRelative: true, .resources(1, 2, 3, 4)), 9, 1, 0, 1, 2, 3, 4
            ),
            Expectation(11, .setTextDrawables(viewId: 9, isRelative: false, .icons(icon, nil, nil, icon))) { parcel, _ in
                for value: Int32 in [9, 0, 1, 1] { parcel.append(value) }
                try icon.write(to: &parcel)
                for value: Int32 in [0, 0, 1] { parcel.append(value) }
                try icon.write(to: &parcel)
            },
            Expectation(13, .setTextSize(viewId: 9, unit: 2, size: 14)) { parcel, _ in
                parcel.append(Int32(9)); parcel.append(Int32(2)); parcel.appendFloat(14)
            },
            Expectation(14, .setPadding(viewId: 9, left: 1, top: 2, right: 3, bottom: 4), 9, 1, 2, 3, 4),
            Expectation(18, .setRemoteInputs(viewId: 9, [RemoteInput(resultKey: "r")])) { parcel, _ in
                parcel.append(Int32(9)); parcel.append(Int32(1)); parcel.append(Int32(1))
                try RemoteInput(resultKey: "r").write(to: &parcel)
            },
            Expectation(19, .setLayoutParameter(viewId: 9, property: 4, value: 20)) { parcel, release in
                parcel.append(Int32(9)); parcel.append(Int32(4))
                if release >= .android12 { parcel.append(Int32(1)) }
                parcel.append(Int32(20))
            },
            Expectation(20, .overrideTextColors(-1), on: to14, -1),
            Expectation(21, .setRippleColor(viewId: 9, colors)) { parcel, _ in
                parcel.append(Int32(9)); parcel.append("android.content.res.ColorStateList")
                try colors.write(to: &parcel)
            },
            Expectation(22, .setIntTag(viewId: 9, key: 1, value: 2), 9, 1, 2),
            Expectation(23, .removeFromParent(viewId: 9), on: from12, 9),
            Expectation(
                24, .callWithResource(viewId: 9, method: "m", parameterType: 4, resourceType: 2, resourceId: 77),
                on: from12
            ) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendString8("m")
                for value: Int32 in [4, 2, 77] { parcel.append(value) }
            },
            Expectation(
                25, .callWithDimension(viewId: 9, method: "m", parameterType: 6, value: 1.5, unit: 1), on: from12
            ) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendString8("m")
                parcel.append(Int32(6)); parcel.appendFloat(1.5); parcel.append(Int32(1))
            },
            Expectation(26, .setChecked(viewId: 9, true), on: from12, 9, 1),
            Expectation(27, .setCheckedRadioButton(viewId: 9, checkedId: 3), on: from12, 9, 3),
            Expectation(28, .setOutlineRadius(viewId: 9, valueType: 2, value: 5), on: from12, 9, 2, 5),
            Expectation(29, .setOnCheckedChangeResponse(viewId: 9, click), on: from12) { parcel, release in
                parcel.append(Int32(9)); parcel.appendStrongBinder(intent.target)
                if release >= .android15 { parcel.append(Int32(0)) }
                parcel.append(Int32(0))
                parcel.append(Int32(1)); parcel.append(Int32(4))
                parcel.append(Int32(1)); parcel.append("name")
            },
            Expectation(
                30, .callForNightMode(viewId: 9, method: "m", light: .int(1), dark: .int(2)), on: from12
            ) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendString8("m")
                for value: Int32 in [4, 1, 2] { parcel.append(value) }
            },
            Expectation(
                30, .callForNightMode(
                    viewId: 9, method: "m", light: .colorStateList(light), dark: .colorStateList(dark)
                ), on: from12
            ) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendString8("m"); parcel.append(Int32(15))
                parcel.append(Int32(1)); try light.write(to: &parcel)
                parcel.append(Int32(1)); try dark.write(to: &parcel)
            },
            Expectation(
                31, .setCollection(viewId: 9, source: .service(service), intentId: 2, isReplacedIntoAction: true),
                on: from15
            ) { parcel, _ in
                for value: Int32 in [9, 2, 1, 1] { parcel.append(value) }
                try service.write(to: &parcel)
            },
            Expectation(
                32, .callWithAttribute(viewId: 9, method: "m", parameterType: 4, resourceType: 2, attributeId: 78),
                on: from12
            ) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendString8("m")
                for value: Int32 in [4, 2, 78] { parcel.append(value) }
            },
            Expectation(34, .setOnStylusHandwriting(viewId: 9, intent), on: from15) { parcel, _ in
                parcel.append(Int32(9)); parcel.appendStrongBinder(intent.target)
            },
            Expectation(35, .setDrawInstructions([[1, 2, 3, 4, 5]]), on: from15) { parcel, _ in
                for value: Int32 in [1, 5, 0] { parcel.append(value) }
                parcel.appendRaw([1, 2, 3, 4, 5])
            },
            Expectation(35, .setDrawInstructions(nil), on: from15, -1),
        ]
    }

    private func checkAction(
        _ action: Action, on release: AndroidRelease, fields: (inout Parcel) throws -> Void
    ) throws {
        try check(RemoteViews(application: application, layoutId: 1, actions: [action]), on: release) { parcel in
            try appendRoot(0, to: &parcel, release)
            try appendApplication(to: &parcel, release)
            appendLayout(1, to: &parcel, release)
            parcel.append(Int32(1))
            try fields(&parcel)
            appendEnd(to: &parcel, release)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func actionsMatchJava(release: AndroidRelease) throws {
        for expectation in expectations {
            #expect(expectation.action.tag == expectation.tag)
            if expectation.releases(release) {
                try checkAction(expectation.action, on: release) { parcel in
                    parcel.append(expectation.tag)
                    try expectation.fields(&parcel, release)
                }
                continue
            }
            AndroidRelease.$scoped.withValue(release) {
                let views = RemoteViews(application: application, layoutId: 1, actions: [expectation.action])
                var parcel = Parcel()
                #expect(throws: RemoteViewsError.unsupportedAction(expectation.tag), "\(release)") {
                    try views.write(to: &parcel)
                }
            }
        }
    }

    /// Each action equals itself and no other.
    @Test func comparesActions() {
        var actions = expectations.map(\.action)
        actions += [
            .call(viewId: 9, method: "m", .int(1)), .call(viewId: 9, method: "m", .int(2)),
            .setBitmap(viewId: 9, method: "m", red), .setBitmap(viewId: 9, method: "m", blue),
            .addViews(viewId: 9, item(1, red)), .addViews(viewId: 9, item(2, red)),
            .setAdapterList(viewId: 9, viewTypeCount: 1, [item(1, red)]),
            .setAdapterList(viewId: 9, viewTypeCount: 1, [item(1, blue)]),
            .setCollection(viewId: 9, source: .items(items)), .setCollection(viewId: 9, source: .items(Items())),
        ]
        for (index, action) in actions.enumerated() {
            #expect(actions.indices.filter { actions[$0] == action } == [index])
        }
        #expect(Set(actions.map(\.tag)).count == 31)
    }

    @Test(arguments: AndroidRelease.allCases)
    func valuesMatchJava(release: AndroidRelease) throws {
        let uri = Uri("content://x"), bundle = Bundle(["k": .string("v")]), intent = Intent(action: "a")
        let values: [(Int32, RemoteViews.Value, (inout Parcel) throws -> Void)] = [
            (1, .bool(true), ints(1)),
            (2, .byte(-3), ints(-3)),
            (3, .short(-4), ints(-4)),
            (4, .int(5), ints(5)),
            (5, .long(6), { $0.append(Int64(6)) }),
            (6, .float(0.5), { $0.appendFloat(0.5) }),
            (7, .double(0.25), { $0.appendDouble(0.25) }),
            (8, .char(65), ints(65)),
            (9, .string("s"), { $0.appendString8("s") }),
            (10, .text("t"), { $0.append(Int32(1)); $0.appendString8("t") }),
            (11, .uri(uri), { $0.append(Int32(1)); try uri.write(to: &$0) }),
            (11, .uri(nil), ints(0)),
            (12, .bitmap(red), { $0.append(Int32(1)); try red.write(to: &$0) }),
            (13, .bundle(bundle), { try bundle.write(to: &$0) }),
            (13, .bundle(nil), ints(-1)),
            (14, .intent(intent), { $0.append(Int32(1)); try intent.write(to: &$0) }),
            (15, .colorStateList(colors), { $0.append(Int32(1)); try colors.write(to: &$0) }),
            (16, .icon(icon), { $0.append(Int32(1)); try icon.write(to: &$0) }),
            (17, .blendMode(3), ints(3)),
        ]
        for (type, value, contents) in values where type != 17 || release >= .android12 {
            try checkAction(.call(viewId: 9, method: "set", value), on: release) { parcel in
                parcel.append(Int32(2)); parcel.append(Int32(9)); parcel.appendString8("set")
                parcel.append(type)
                try contents(&parcel)
            }
        }
    }

    // MARK: Collections

    private func item(_ layoutId: Int32, _ bitmap: Bitmap) -> RemoteViews {
        RemoteViews(application: application, layoutId: layoutId, actions: [
            .setBitmap(viewId: 1, method: "b", bitmap),
        ])
    }

    /// An ``item(_:_:)`` from its layout ID on.
    private func appendItem(_ layoutId: Int32, bitmap: Int32, to parcel: inout Parcel, _ release: AndroidRelease) {
        appendLayout(layoutId, to: &parcel, release)
        parcel.append(Int32(1)); parcel.append(Int32(12)); parcel.append(Int32(1))
        parcel.appendString8("b"); parcel.append(bitmap)
        appendEnd(to: &parcel, release)
    }

    /// Two items, as Android 12 writes them on their own or in an action.
    private func appendSeparateItems(to parcel: inout Parcel) throws {
        parcel.append(Int32(2))
        parcel.append(Int32(2)); parcel.append(Int64(10)); parcel.append(Int64(11))
        parcel.append(Int32(2))
        for (layoutId, bitmap) in [(Int32(1), red), (2, blue)] {
            parcel.append(Int32(1))
            try appendRoot(0, bitmaps: [bitmap], to: &parcel, .android12)
            try appendApplication(to: &parcel, .android12)
            appendItem(layoutId, bitmap: 0, to: &parcel, .android12)
        }
        parcel.append(Int32(1)); parcel.append(Int32(3))
    }

    private func appendSharedHeader(isAttached: Bool, to parcel: inout Parcel) {
        parcel.append(Int32(1)); parcel.append(Int32(3)); parcel.append(Int32(2))
        parcel.append(Int32(2)); parcel.append(Int64(10)); parcel.append(Int64(11))
        parcel.append(Int32(isAttached ? 1 : 0))
    }

    private var items: Items {
        var items = Items([Items.Item(id: 10, views: item(1, red)), Items.Item(id: 11, views: item(2, blue))])
        items.hasStableIds = true
        items.viewTypeCount = 3
        return items
    }

    @Test(arguments: AndroidRelease.allCases.filter { $0 >= .android12 })
    func collectionItemsMatchJava(release: AndroidRelease) throws {
        try check(items, on: release) { parcel in
            guard release >= .android13 else { return try appendSeparateItems(to: &parcel) }
            appendSharedHeader(isAttached: false, to: &parcel)
            try appendRoot(0, bitmaps: [red, blue], to: &parcel, release)
            let first = try appendApplication(to: &parcel, release)
            appendItem(1, bitmap: 0, to: &parcel, release)
            parcel.append(Int32(0))
            appendRepeatedApplication(first, to: &parcel, release)
            appendItem(2, bitmap: 1, to: &parcel, release)
        }
    }

    @Test(arguments: AndroidRelease.allCases.filter { $0 >= .android12 })
    func attachedCollectionsMatchJava(release: AndroidRelease) throws {
        let views = RemoteViews(application: application, layoutId: 7, actions: [
            .setCollection(viewId: 9, source: .items(items)),
        ])
        try check(views, on: release) { parcel in
            try appendRoot(0, bitmaps: release >= .android13 ? [red, blue] : [], to: &parcel, release)
            let first = try appendApplication(to: &parcel, release)
            appendLayout(7, to: &parcel, release)
            parcel.append(Int32(1)); parcel.append(Int32(31)); parcel.append(Int32(9))
            if release >= .android13 {
                if release >= .android15 { for value: Int32 in [-1, 0, 0] { parcel.append(value) } }
                appendSharedHeader(isAttached: true, to: &parcel)
                for index: Int32 in 0 ..< 2 {
                    parcel.append(Int32(0))
                    appendRepeatedApplication(first, to: &parcel, release)
                    appendItem(index + 1, bitmap: index, to: &parcel, release)
                }
            } else {
                parcel.append(Int32(1))
                try appendSeparateItems(to: &parcel)
            }
            appendEnd(to: &parcel, release)
        }
    }

    @Test(arguments: [AndroidRelease.android15, .android16])
    func collectionCacheMatchesJava(release: AndroidRelease) throws {
        var views = RemoteViews(application: application, layoutId: 7)
        views.collectionCache = [RemoteViews.CachedCollection(intentId: 3, intentUri: "intent:", items: items)]
        try check(views, on: release) { parcel in
            parcel.append(Int32(0))
            parcel.append(Int32(2))
            for bitmap in [red, blue] { parcel.append(Int32(1)); try bitmap.write(to: &parcel) }
            parcel.append(Int32(1)); parcel.append(Int32(3)); parcel.appendString8("intent:")
            appendSharedHeader(isAttached: true, to: &parcel)
            parcel.append(Int32(0))
            let first = try appendApplication(to: &parcel, release)
            appendItem(1, bitmap: 0, to: &parcel, release)
            parcel.append(Int32(0))
            appendRepeatedApplication(first, to: &parcel, release)
            appendItem(2, bitmap: 1, to: &parcel, release)
            appendRepeatedApplication(first, to: &parcel, release)
            appendLayout(7, to: &parcel, release)
            parcel.append(Int32(0)); appendEnd(to: &parcel, release)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func adapterListMatchesJava(release: AndroidRelease) throws {
        let action = Action.setAdapterList(viewId: 9, viewTypeCount: 2, [item(1, red)])
        guard release < .android15 else {
            AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel()
                #expect(throws: RemoteViewsError.unsupportedAction(15)) {
                    try RemoteViews(application: application, layoutId: 7, actions: [action]).write(to: &parcel)
                }
            }
            return
        }
        try check(RemoteViews(application: application, layoutId: 7, actions: [action]), on: release) { parcel in
            try appendRoot(0, to: &parcel, release)
            let first = try appendApplication(to: &parcel, release)
            appendLayout(7, to: &parcel, release)
            for value: Int32 in [1, 15, 9, 2, 1, 1] { parcel.append(value) }
            // A list's views are outermost ones, with their own bitmaps.
            try appendRoot(0, bitmaps: [red], to: &parcel, release)
            if release >= .android13 {
                appendRepeatedApplication(first, to: &parcel, release)
            } else {
                try appendApplication(to: &parcel, release)
            }
            appendItem(1, bitmap: 0, to: &parcel, release)
            appendEnd(to: &parcel, release)
        }
    }

    // MARK: Limits

    @Test func rejectsStyledText() throws {
        try AndroidRelease.$scoped.withValue(.android16) {
            var parcel = Parcel()
            try appendRoot(0, to: &parcel, .android16)
            try appendApplication(to: &parcel, .android16)
            appendLayout(1, to: &parcel, .android16)
            for value: Int32 in [1, 2, 9] { parcel.append(value) }
            parcel.appendString8("setText"); parcel.append(Int32(10)); parcel.append(Int32(0))
            var reader = parcel.reader()
            #expect(throws: ParcelError.invalidLength(0)) { try RemoteViews(from: &reader) }
        }
    }

    /// As Java does, which only reads actions for a positive count.
    @Test func negativeActionCountIsNone() throws {
        try AndroidRelease.$scoped.withValue(.android16) {
            var parcel = Parcel()
            try appendRoot(0, to: &parcel, .android16)
            try appendApplication(to: &parcel, .android16)
            appendLayout(1, to: &parcel, .android16)
            parcel.append(Int32(-1))
            appendEnd(to: &parcel, .android16)
            var reader = parcel.reader()
            #expect(try RemoteViews(from: &reader) == RemoteViews(application: application, layoutId: 1))
        }
    }

    @Test func rejectsUnknownTags() throws {
        for (tag, release) in [(Int32(9), AndroidRelease.android16), (31, .android11), (20, .android15), (99, .android12)] {
            try AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel()
                try appendRoot(0, to: &parcel, release)
                try appendApplication(to: &parcel, release)
                appendLayout(1, to: &parcel, release)
                for value: Int32 in [1, tag, 0, 0] { parcel.append(value) }
                var reader = parcel.reader()
                #expect(throws: RemoteViewsError.unsupportedAction(tag)) { try RemoteViews(from: &reader) }
            }
        }
    }

    @Test func rejectsDeepNesting() throws {
        func nested(_ levels: Int) -> RemoteViews {
            (0 ..< levels).reduce(RemoteViews(application: application, layoutId: 0)) { views, _ in
                RemoteViews(application: application, layoutId: 1, actions: [.addViews(viewId: 1, views)])
            }
        }
        for release in AndroidRelease.allCases {
            try AndroidRelease.$scoped.withValue(release) {
                var allowed = Parcel()
                try nested(RemoteViews.maximumDepth).write(to: &allowed)
                var reader = allowed.reader()
                #expect(try RemoteViews(from: &reader) == nested(RemoteViews.maximumDepth))
                var tooDeep = Parcel()
                try nested(RemoteViews.maximumDepth + 1).write(to: &tooDeep)
                var other = tooDeep.reader()
                #expect(throws: RemoteViewsError.nestedTooDeeply) { try RemoteViews(from: &other) }
            }
        }
    }

    @Test func rejectsWhatJavaCannotRead() throws {
        AndroidRelease.$scoped.withValue(.android13) {
            var parcel = Parcel()
            #expect(throws: RemoteViewsError.missingApplication) {
                try RemoteViews(application: nil, layoutId: 1).write(to: &parcel)
            }
        }
        AndroidRelease.$scoped.withValue(.android14) {
            var parcel = Parcel()
            let many = RemoteViews(.sizes(Array(repeating: RemoteViews(application: application, layoutId: 1), count: 17)))
            #expect(throws: RemoteViewsError.tooManySizes(17)) { try many.write(to: &parcel) }
            let night = RemoteViews(application: application, layoutId: 1, actions: [
                .callForNightMode(viewId: 1, method: "m", light: .int(1), dark: .icon(nil)),
            ])
            #expect(throws: RemoteViewsError.unsupportedValueType(16)) { try night.write(to: &parcel) }
        }
    }
}
