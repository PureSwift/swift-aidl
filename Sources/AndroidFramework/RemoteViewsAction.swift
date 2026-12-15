import Binder

extension RemoteViews {

    /// A change ``RemoteViews`` makes to a view of its layout.
    ///
    /// Each case is a subclass of `RemoteViews.Action`. Reading or writing one
    /// that ``AndroidRelease/current`` does not have throws
    /// ``RemoteViewsError/unsupportedAction(_:)``.
    public indirect enum Action: Equatable, Sendable {

        case setOnClickResponse(viewId: Int32, Response)

        /// Call a method of the view with one argument, such as `setText`.
        case call(viewId: Int32, method: String?, Value)

        /// - Parameters:
        ///   - background: Tint the background rather than an image view's image.
        ///   - mode: A `PorterDuff.Mode`.
        case setDrawableTint(viewId: Int32, background: Bool, color: Int32, mode: Int32)

        /// Add views to a view group.
        ///
        /// - Parameters:
        ///   - index: Where to add them, `-1` for the end.
        ///   - stableId: Identifies them when the layout is reapplied, `-1` for
        ///     none. Android 12 added it.
        case addViews(viewId: Int32, index: Int32 = -1, stableId: Int32 = -1, RemoteViews)

        /// Show the next or previous child of a view animator.
        case navigate(viewId: Int32, toNext: Bool)

        /// Choose the view shown in place of an empty adapter view.
        case setEmptyView(viewId: Int32, emptyViewId: Int32)

        /// Remove the children of a view group.
        ///
        /// - Parameter keptViewId: A child to keep, `-2` for none.
        case removeViews(viewId: Int32, keptViewId: Int32 = -2)

        /// The intent each item's ``Response/fillIntent`` is filled into.
        case setPendingIntentTemplate(viewId: Int32, PendingIntent?)

        /// Fill a collection from a `RemoteViewsService`.
        case setAdapterService(viewId: Int32, Intent?)

        case setTextDrawables(viewId: Int32, isRelative: Bool, TextDrawables)

        /// Call a method of the view with a bitmap, such as `setImageBitmap`.
        case setBitmap(viewId: Int32, method: String?, Bitmap?)

        /// - Parameter unit: `TypedValue.COMPLEX_UNIT_*`, such as `2` for sp.
        case setTextSize(viewId: Int32, unit: Int32, size: Float)

        /// In pixels.
        case setPadding(viewId: Int32, left: Int32, top: Int32, right: Int32, bottom: Int32)

        /// Fill a collection from a list. Android 15 removed it.
        case setAdapterList(viewId: Int32, viewTypeCount: Int32, [RemoteViews]?)

        case setRemoteInputs(viewId: Int32, [RemoteInput]?)

        /// - Parameters:
        ///   - property: A margin or size, as `LayoutParamAction` numbers them.
        ///   - valueType: `VALUE_TYPE_*`: `1` pixels, `2` a dimension, `3` a
        ///     resource, `4` an attribute. Android 12 added it.
        case setLayoutParameter(viewId: Int32, property: Int32, valueType: Int32 = 1, value: Int32)

        /// Give all text one color. Android 15 removed it.
        case overrideTextColors(Int32)

        case setRippleColor(viewId: Int32, ColorStateList?)

        case setIntTag(viewId: Int32, key: Int32, value: Int32)

        // MARK: Android 12

        case removeFromParent(viewId: Int32)

        /// Call a method with the value of a resource.
        ///
        /// - Parameters:
        ///   - parameterType: The type of the argument; see ``Value/type``.
        ///   - resourceType: `1` a dimension, `2` a color, `3` a string.
        case callWithResource(
            viewId: Int32, method: String?, parameterType: Int32, resourceType: Int32, resourceId: Int32
        )

        /// As ``callWithResource(viewId:method:parameterType:resourceType:resourceId:)``,
        /// for an attribute of the theme.
        case callWithAttribute(
            viewId: Int32, method: String?, parameterType: Int32, resourceType: Int32, attributeId: Int32
        )

        /// Call a method with a dimension converted to pixels.
        ///
        /// - Parameter unit: `TypedValue.COMPLEX_UNIT_*`, such as `1` for dp.
        case callWithDimension(viewId: Int32, method: String?, parameterType: Int32, value: Float, unit: Int32)

        /// Call a method with one value by day and another by night. Both are
        /// ``Value/int(_:)``, ``Value/icon(_:)`` or ``Value/colorStateList(_:)``.
        case callForNightMode(viewId: Int32, method: String?, light: Value, dark: Value)

        case setChecked(viewId: Int32, Bool)

        case setCheckedRadioButton(viewId: Int32, checkedId: Int32)

        /// - Parameter valueType: As for a layout parameter.
        case setOutlineRadius(viewId: Int32, valueType: Int32, value: Int32)

        case setOnCheckedChangeResponse(viewId: Int32, Response)

        /// Fill a collection.
        ///
        /// - Parameters:
        ///   - intentId: The ``RemoteViews/CachedCollection`` with the service's
        ///     items, `-1` for none. Android 15 added it.
        ///   - isReplacedIntoAction: Whether the items replaced a service's.
        ///     Android 15 added it.
        case setCollection(
            viewId: Int32, source: CollectionSource, intentId: Int32 = -1, isReplacedIntoAction: Bool = false
        )

        // MARK: Android 15

        case setOnStylusHandwriting(viewId: Int32, PendingIntent?)

        /// Draw with the instructions of a Remote Compose document.
        case setDrawInstructions([[UInt8]]?)
    }

    /// An argument of ``Action/call(viewId:method:_:)``.
    public enum Value: Equatable, Sendable {
        case bool(Bool)
        case byte(Int8)
        case short(Int16)
        case int(Int32)
        case long(Int64)
        case float(Float)
        case double(Double)
        case char(UInt16)
        case string(String?)

        /// A `CharSequence`. Styled text cannot be read.
        case text(String?)
        case uri(Uri?)
        case bitmap(Bitmap?)
        case bundle(Bundle?)
        case intent(Intent?)
        case colorStateList(ColorStateList?)
        case icon(Icon?)

        /// A `BlendMode`. Android 12 added it.
        case blendMode(Int32)
    }

    /// What to do when a view is clicked or checked.
    ///
    /// `RemoteViews.RemoteResponse`. Android 12 added the interaction type.
    public struct Response: Equatable, Sendable {

        public var pendingIntent: PendingIntent?

        /// Filled into the collection's
        /// ``Action/setPendingIntentTemplate(viewId:_:)``. Before Android 15, not
        /// written together with a pending intent.
        public var fillIntent: Intent?

        /// `0` a click, `1` a change of the checked state.
        public var interactionType: Int32 = 0

        /// The views that take part in an activity transition.
        public var sharedViewIds: [Int32]?

        /// Their names, one for each.
        public var sharedElementNames: [String?]?

        public init(pendingIntent: PendingIntent? = nil, fillIntent: Intent? = nil) {
            self.pendingIntent = pendingIntent
            self.fillIntent = fillIntent
        }
    }

    /// The drawables around a text view's text. With a relative position, the
    /// first is at the start and the third at the end.
    public enum TextDrawables: Equatable, Sendable {

        /// `0` for none.
        case resources(Int32, Int32, Int32, Int32)
        case icons(Icon?, Icon?, Icon?, Icon?)
    }

    /// Where the items of a collection come from.
    public enum CollectionSource: Equatable, Sendable {

        case items(RemoteCollectionItems)

        /// A `RemoteViewsService`. Only from Android 15; before, use
        /// ``Action/setAdapterService(viewId:_:)``.
        case service(Intent)
    }
}

// MARK: - Wire format

extension RemoteViews.Action {

    /// The number Java identifies the action by.
    public var tag: Int32 {
        switch self {
        case .setOnClickResponse: 1
        case .call: 2
        case .setDrawableTint: 3
        case .addViews: 4
        case .navigate: 5
        case .setEmptyView: 6
        case .removeViews: 7
        case .setPendingIntentTemplate: 8
        case .setAdapterService: 10
        case .setTextDrawables: 11
        case .setBitmap: 12
        case .setTextSize: 13
        case .setPadding: 14
        case .setAdapterList: 15
        case .setRemoteInputs: 18
        case .setLayoutParameter: 19
        case .overrideTextColors: 20
        case .setRippleColor: 21
        case .setIntTag: 22
        case .removeFromParent: 23
        case .callWithResource: 24
        case .callWithDimension: 25
        case .setChecked: 26
        case .setCheckedRadioButton: 27
        case .setOutlineRadius: 28
        case .setOnCheckedChangeResponse: 29
        case .callForNightMode: 30
        case .setCollection: 31
        case .callWithAttribute: 32
        case .setOnStylusHandwriting: 34
        case .setDrawInstructions: 35
        }
    }

    /// Whether ``AndroidRelease/current`` has an action.
    private static func isSupported(_ tag: Int32) -> Bool {
        switch tag {
        case 15, 20: AndroidRelease.current < .android15
        case 23 ... 32: AndroidRelease.current >= .android12
        case 34, 35: AndroidRelease.current >= .android15
        default: true
        }
    }

    /// - Parameter applications: That of the layout the action is in, if any.
    init(
        from reader: inout Parcel.Reader, bitmaps: [Bitmap?], applications: [ApplicationInfo], depth: Int
    ) throws {
        let tag = try reader.readInt32()
        guard Self.isSupported(tag) else { throw RemoteViewsError.unsupportedAction(tag) }
        // Actions holding views are read apart from the rest, so that nesting
        // them takes little stack.
        switch tag {
        case 4:
            self = try Self.readAddViews(from: &reader, bitmaps: bitmaps, applications: applications, depth: depth)
        case 15:
            self = try Self.readAdapterList(from: &reader, depth: depth)
        case 31:
            self = try Self.readCollection(from: &reader, bitmaps: bitmaps, depth: depth)
        default:
            self = try Self.readFlat(tag, from: &reader, bitmaps: bitmaps)
        }
    }

    @inline(never)
    private static func readAddViews(
        from reader: inout Parcel.Reader, bitmaps: [Bitmap?], applications: [ApplicationInfo], depth: Int
    ) throws -> Self {
        let viewId = try reader.readInt32()
        let index = try reader.readInt32()
        let stableId = AndroidRelease.current >= .android12 ? try reader.readInt32() : -1
        return .addViews(
            viewId: viewId, index: index, stableId: stableId,
            try RemoteViews(childFrom: &reader, bitmaps: bitmaps, inherited: applications, depth: depth + 1)
        )
    }

    @inline(never)
    private static func readAdapterList(from reader: inout Parcel.Reader, depth: Int) throws -> Self {
        let viewId = try reader.readInt32()
        let viewTypeCount = try reader.readInt32()
        let views = try reader.readArray { reader in
            try reader.readInt32() != 0 ? try RemoteViews.readRoot(from: &reader, depth: depth + 1).views : nil
        }
        return .setAdapterList(viewId: viewId, viewTypeCount: viewTypeCount, views?.compactMap { $0 })
    }

    @inline(never)
    private static func readCollection(
        from reader: inout Parcel.Reader, bitmaps: [Bitmap?], depth: Int
    ) throws -> Self {
        let release = AndroidRelease.current
        let viewId = try reader.readInt32()
        var intentId: Int32 = -1
        var isReplaced = false
        if release >= .android15 {
            intentId = try reader.readInt32()
            isReplaced = try reader.readBool()
            if let service = try readService(from: &reader) {
                return .setCollection(
                    viewId: viewId, source: service, intentId: intentId, isReplacedIntoAction: isReplaced
                )
            }
        } else if release < .android13 {
            let marker = try reader.readInt32()
            guard marker != 0 else { throw ParcelError.invalidLength(marker) }
        }
        let items = try RemoteViews.RemoteCollectionItems(from: &reader, bitmaps: bitmaps, depth: depth + 1)
        return .setCollection(
            viewId: viewId, source: .items(items), intentId: intentId, isReplacedIntoAction: isReplaced
        )
    }

    @inline(never)
    private static func readService(from reader: inout Parcel.Reader) throws -> RemoteViews.CollectionSource? {
        try reader.readPresent(Intent.self).map { .service($0) }
    }

    /// An action that holds no views.
    @inline(never)
    private static func readFlat(
        _ tag: Int32, from reader: inout Parcel.Reader, bitmaps: [Bitmap?]
    ) throws -> Self {
        let release = AndroidRelease.current
        switch tag {
        case 20:
            return .overrideTextColors(try reader.readInt32())
        case 35:
            return .setDrawInstructions(try reader.readArray { try $0.readBlob() })
        default:
            break
        }
        // Unknown tags are caught below, before the view ID means anything.
        let viewId = try reader.readInt32()
        switch tag {
        case 1:
            return .setOnClickResponse(viewId: viewId, try RemoteViews.Response(from: &reader))
        case 2:
            let method = try reader.readString8()
            return .call(viewId: viewId, method: method, try RemoteViews.Value(from: &reader))
        case 3:
            return .setDrawableTint(
                viewId: viewId, background: try reader.readInt32() != 0, color: try reader.readInt32(),
                mode: try reader.readInt32()
            )
        case 5:
            return .navigate(viewId: viewId, toNext: try reader.readBool())
        case 6:
            return .setEmptyView(viewId: viewId, emptyViewId: try reader.readInt32())
        case 7:
            return .removeViews(viewId: viewId, keptViewId: try reader.readInt32())
        case 8:
            return .setPendingIntentTemplate(viewId: viewId, try reader.readOptionalPendingIntent())
        case 10:
            return .setAdapterService(viewId: viewId, try reader.readPresent(Intent.self))
        case 11:
            let isRelative = try reader.readInt32() != 0
            return .setTextDrawables(
                viewId: viewId, isRelative: isRelative, try RemoteViews.TextDrawables(from: &reader)
            )
        case 12:
            let method = try reader.readString8()
            let index = Int(try reader.readInt32())
            return .setBitmap(
                viewId: viewId, method: method, bitmaps.indices.contains(index) ? bitmaps[index] : nil
            )
        case 13:
            return .setTextSize(viewId: viewId, unit: try reader.readInt32(), size: try reader.readFloat())
        case 14:
            return .setPadding(
                viewId: viewId, left: try reader.readInt32(), top: try reader.readInt32(),
                right: try reader.readInt32(), bottom: try reader.readInt32()
            )
        case 18:
            return .setRemoteInputs(viewId: viewId, try reader.readTypedArray(RemoteInput.self))
        case 19:
            let property = try reader.readInt32()
            let valueType = release >= .android12 ? try reader.readInt32() : 1
            return .setLayoutParameter(
                viewId: viewId, property: property, valueType: valueType, value: try reader.readInt32()
            )
        case 21:
            return .setRippleColor(viewId: viewId, try reader.readParcelable(ColorStateList.self))
        case 22:
            return .setIntTag(viewId: viewId, key: try reader.readInt32(), value: try reader.readInt32())
        case 23:
            return .removeFromParent(viewId: viewId)
        case 24:
            return .callWithResource(
                viewId: viewId, method: try reader.readString8(), parameterType: try reader.readInt32(),
                resourceType: try reader.readInt32(), resourceId: try reader.readInt32()
            )
        case 25:
            return .callWithDimension(
                viewId: viewId, method: try reader.readString8(), parameterType: try reader.readInt32(),
                value: try reader.readFloat(), unit: try reader.readInt32()
            )
        case 26:
            return .setChecked(viewId: viewId, try reader.readBool())
        case 27:
            return .setCheckedRadioButton(viewId: viewId, checkedId: try reader.readInt32())
        case 28:
            return .setOutlineRadius(
                viewId: viewId, valueType: try reader.readInt32(), value: try reader.readInt32()
            )
        case 29:
            return .setOnCheckedChangeResponse(viewId: viewId, try RemoteViews.Response(from: &reader))
        case 30:
            let method = try reader.readString8()
            let type = try reader.readInt32()
            guard RemoteViews.Value.hasNightMode(type) else { throw RemoteViewsError.unsupportedValueType(type) }
            return .callForNightMode(
                viewId: viewId, method: method, light: try RemoteViews.Value(type: type, from: &reader),
                dark: try RemoteViews.Value(type: type, from: &reader)
            )
        case 32:
            return .callWithAttribute(
                viewId: viewId, method: try reader.readString8(), parameterType: try reader.readInt32(),
                resourceType: try reader.readInt32(), attributeId: try reader.readInt32()
            )
        case 34:
            return .setOnStylusHandwriting(viewId: viewId, try reader.readOptionalPendingIntent())
        default:
            throw RemoteViewsError.unsupportedAction(tag)
        }
    }

    func write(to parcel: inout Parcel, bitmaps: [Bitmap], applications: [ApplicationInfo]) throws {
        guard Self.isSupported(tag) else { throw RemoteViewsError.unsupportedAction(tag) }
        parcel.append(tag)
        switch tag {
        case 4: try writeAddViews(to: &parcel, bitmaps: bitmaps, applications: applications)
        case 15: try writeAdapterList(to: &parcel)
        case 31: try writeCollection(to: &parcel, bitmaps: bitmaps)
        default: try writeFlat(to: &parcel, bitmaps: bitmaps)
        }
    }

    @inline(never)
    private func writeAddViews(
        to parcel: inout Parcel, bitmaps: [Bitmap], applications: [ApplicationInfo]
    ) throws {
        guard case let .addViews(viewId, index, stableId, views) = self else { return }
        parcel.append(viewId)
        parcel.append(index)
        if AndroidRelease.current >= .android12 { parcel.append(stableId) }
        try views.write(to: &parcel, bitmaps: bitmaps, isRoot: false, inherited: applications)
    }

    @inline(never)
    private func writeAdapterList(to parcel: inout Parcel) throws {
        guard case let .setAdapterList(viewId, viewTypeCount, views) = self else { return }
        parcel.append(viewId)
        parcel.append(viewTypeCount)
        try parcel.appendTypedArray(views)
    }

    @inline(never)
    private func writeCollection(to parcel: inout Parcel, bitmaps: [Bitmap]) throws {
        guard case let .setCollection(viewId, source, intentId, isReplaced) = self else { return }
        let release = AndroidRelease.current
        parcel.append(viewId)
        if release >= .android15 {
            parcel.append(intentId)
            parcel.append(isReplaced)
        }
        switch source {
        case let .service(intent):
            guard release >= .android15 else { throw RemoteViewsError.unsupportedAction(tag) }
            try parcel.appendPresent(intent)
        case let .items(items):
            // No service intent on 15, or the items' presence marker on 12.
            if release >= .android15 { parcel.append(Int32(0)) }
            if release < .android13 { parcel.append(Int32(1)) }
            try items.write(to: &parcel, bitmaps: bitmaps)
        }
    }

    /// The fields of an action that holds no views.
    @inline(never)
    private func writeFlat(to parcel: inout Parcel, bitmaps: [Bitmap]) throws {
        let release = AndroidRelease.current
        switch self {
        case .addViews, .setAdapterList, .setCollection:
            break
        case let .setOnClickResponse(viewId, response), let .setOnCheckedChangeResponse(viewId, response):
            parcel.append(viewId)
            try response.write(to: &parcel)
        case let .call(viewId, method, value):
            parcel.append(viewId)
            parcel.appendString8(method)
            parcel.append(value.type)
            try value.write(to: &parcel)
        case let .setDrawableTint(viewId, background, color, mode):
            parcel.append(viewId)
            parcel.append(background)
            parcel.append(color)
            parcel.append(mode)
        case let .navigate(viewId, toNext):
            parcel.append(viewId)
            parcel.append(toNext)
        case let .setEmptyView(viewId, value), let .removeViews(viewId, value),
            let .setCheckedRadioButton(viewId, value):
            parcel.append(viewId)
            parcel.append(value)
        case let .setPendingIntentTemplate(viewId, intent), let .setOnStylusHandwriting(viewId, intent):
            parcel.append(viewId)
            parcel.appendStrongBinder(intent?.target)
        case let .setAdapterService(viewId, intent):
            parcel.append(viewId)
            try parcel.appendPresent(intent)
        case let .setTextDrawables(viewId, isRelative, drawables):
            parcel.append(viewId)
            parcel.append(isRelative)
            try drawables.write(to: &parcel)
        case let .setBitmap(viewId, method, bitmap):
            parcel.append(viewId)
            parcel.appendString8(method)
            parcel.append(Int32(bitmap.flatMap { bitmaps.firstIndex(of: $0) } ?? -1))
        case let .setTextSize(viewId, unit, size):
            parcel.append(viewId)
            parcel.append(unit)
            parcel.appendFloat(size)
        case let .setPadding(viewId, left, top, right, bottom):
            for value in [viewId, left, top, right, bottom] { parcel.append(value) }
        case let .setRemoteInputs(viewId, inputs):
            parcel.append(viewId)
            try parcel.appendTypedArray(inputs)
        case let .setLayoutParameter(viewId, property, valueType, value):
            parcel.append(viewId)
            parcel.append(property)
            if release >= .android12 { parcel.append(valueType) }
            parcel.append(value)
        case let .overrideTextColors(color):
            parcel.append(color)
        case let .setRippleColor(viewId, colors):
            parcel.append(viewId)
            try parcel.appendParcelable(colors)
        case let .setIntTag(viewId, key, value):
            for value in [viewId, key, value] { parcel.append(value) }
        case let .removeFromParent(viewId):
            parcel.append(viewId)
        case let .callWithResource(viewId, method, parameterType, resourceType, resourceId),
            let .callWithAttribute(viewId, method, parameterType, resourceType, resourceId):
            parcel.append(viewId)
            parcel.appendString8(method)
            for value in [parameterType, resourceType, resourceId] { parcel.append(value) }
        case let .callWithDimension(viewId, method, parameterType, value, unit):
            parcel.append(viewId)
            parcel.appendString8(method)
            parcel.append(parameterType)
            parcel.appendFloat(value)
            parcel.append(unit)
        case let .callForNightMode(viewId, method, light, dark):
            guard RemoteViews.Value.hasNightMode(light.type), light.type == dark.type else {
                throw RemoteViewsError.unsupportedValueType(dark.type)
            }
            parcel.append(viewId)
            parcel.appendString8(method)
            parcel.append(light.type)
            try light.write(to: &parcel)
            try dark.write(to: &parcel)
        case let .setChecked(viewId, isChecked):
            parcel.append(viewId)
            parcel.append(isChecked)
        case let .setOutlineRadius(viewId, valueType, value):
            for value in [viewId, valueType, value] { parcel.append(value) }
        case let .setDrawInstructions(instructions):
            parcel.append(Int32(instructions?.count ?? -1))
            for instruction in instructions ?? [] { parcel.appendBlob(instruction) }
        }
    }

    /// Add the distinct bitmaps that are written with the outermost views.
    func collectBitmaps(into bitmaps: inout [Bitmap]) {
        switch self {
        case let .setBitmap(_, _, bitmap?):
            if !bitmaps.contains(bitmap) { bitmaps.append(bitmap) }
        case let .addViews(_, _, _, views):
            views.collectBitmaps(into: &bitmaps)
        case let .setCollection(_, .items(collection), _, _) where AndroidRelease.current >= .android13:
            for item in collection.items { item.views.collectBitmaps(into: &bitmaps) }
        default:
            break
        }
    }

    var pendingIntents: [PendingIntent] {
        switch self {
        case let .setOnClickResponse(_, response), let .setOnCheckedChangeResponse(_, response):
            response.pendingIntent.map { [$0] } ?? []
        case let .setPendingIntentTemplate(_, intent), let .setOnStylusHandwriting(_, intent):
            intent.map { [$0] } ?? []
        case let .addViews(_, _, _, views): views.pendingIntents
        case let .setAdapterList(_, _, views): (views ?? []).flatMap(\.pendingIntents)
        case let .setCollection(_, .items(collection), _, _): collection.items.flatMap(\.views.pendingIntents)
        default: []
        }
    }
}

// MARK: - Equality

extension RemoteViews.Action {

    /// Written out because the compiler's version has one frame with room for
    /// every case, which nested views would repeat on the stack at each level.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard lhs.tag == rhs.tag else { return false }
        switch lhs.tag {
        case 4: return equalAddedViews(lhs, rhs)
        case 15: return equalAdapterLists(lhs, rhs)
        case 31: return equalCollections(lhs, rhs)
        default: return equalFlat(lhs, rhs)
        }
    }

    @inline(never)
    private static func equalAddedViews(_ lhs: Self, _ rhs: Self) -> Bool {
        guard case let .addViews(a, b, c, d) = lhs, case let .addViews(v, w, x, y) = rhs else { return false }
        return a == v && b == w && c == x && d == y
    }

    @inline(never)
    private static func equalAdapterLists(_ lhs: Self, _ rhs: Self) -> Bool {
        guard case let .setAdapterList(a, b, c) = lhs, case let .setAdapterList(v, w, x) = rhs else { return false }
        return a == v && b == w && c == x
    }

    @inline(never)
    private static func equalCollections(_ lhs: Self, _ rhs: Self) -> Bool {
        guard case let .setCollection(a, b, c, d) = lhs, case let .setCollection(v, w, x, y) = rhs else { return false }
        return a == v && c == x && d == y && b == w
    }

    /// Actions that hold no views.
    @inline(never)
    private static func equalFlat(_ lhs: Self, _ rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case let (.overrideTextColors(a), .overrideTextColors(v)): a == v
        case let (.removeFromParent(a), .removeFromParent(v)): a == v
        case let (.setDrawInstructions(a), .setDrawInstructions(v)): a == v
        case let (.setOnClickResponse(a, b), .setOnClickResponse(v, w)): (a, b) == (v, w)
        case let (.setEmptyView(a, b), .setEmptyView(v, w)): (a, b) == (v, w)
        case let (.removeViews(a, b), .removeViews(v, w)): (a, b) == (v, w)
        case let (.navigate(a, b), .navigate(v, w)): (a, b) == (v, w)
        case let (.setPendingIntentTemplate(a, b), .setPendingIntentTemplate(v, w)): (a, b) == (v, w)
        case let (.setAdapterService(a, b), .setAdapterService(v, w)): (a, b) == (v, w)
        case let (.setRemoteInputs(a, b), .setRemoteInputs(v, w)): (a, b) == (v, w)
        case let (.setRippleColor(a, b), .setRippleColor(v, w)): (a, b) == (v, w)
        case let (.setChecked(a, b), .setChecked(v, w)): (a, b) == (v, w)
        case let (.setCheckedRadioButton(a, b), .setCheckedRadioButton(v, w)): (a, b) == (v, w)
        case let (.setOnCheckedChangeResponse(a, b), .setOnCheckedChangeResponse(v, w)): (a, b) == (v, w)
        case let (.setOnStylusHandwriting(a, b), .setOnStylusHandwriting(v, w)): (a, b) == (v, w)
        case let (.call(a, b, c), .call(v, w, x)): (a, b, c) == (v, w, x)
        case let (.setTextDrawables(a, b, c), .setTextDrawables(v, w, x)): (a, b, c) == (v, w, x)
        case let (.setBitmap(a, b, c), .setBitmap(v, w, x)): (a, b, c) == (v, w, x)
        case let (.setTextSize(a, b, c), .setTextSize(v, w, x)): (a, b, c) == (v, w, x)
        case let (.setIntTag(a, b, c), .setIntTag(v, w, x)): (a, b, c) == (v, w, x)
        case let (.setOutlineRadius(a, b, c), .setOutlineRadius(v, w, x)): (a, b, c) == (v, w, x)
        case let (.setDrawableTint(a, b, c, d), .setDrawableTint(v, w, x, y)): (a, b, c, d) == (v, w, x, y)
        case let (.setLayoutParameter(a, b, c, d), .setLayoutParameter(v, w, x, y)): (a, b, c, d) == (v, w, x, y)
        case let (.callForNightMode(a, b, c, d), .callForNightMode(v, w, x, y)): (a, b, c, d) == (v, w, x, y)
        case let (.setPadding(a, b, c, d, e), .setPadding(v, w, x, y, z)): (a, b, c, d, e) == (v, w, x, y, z)
        case let (.callWithResource(a, b, c, d, e), .callWithResource(v, w, x, y, z)): (a, b, c, d, e) == (v, w, x, y, z)
        case let (.callWithAttribute(a, b, c, d, e), .callWithAttribute(v, w, x, y, z)): (a, b, c, d, e) == (v, w, x, y, z)
        case let (.callWithDimension(a, b, c, d, e), .callWithDimension(v, w, x, y, z)): (a, b, c, d, e) == (v, w, x, y, z)
        default: false
        }
    }
}

extension RemoteViews.Value {

    /// The number Java identifies the type by.
    public var type: Int32 {
        switch self {
        case .bool: 1
        case .byte: 2
        case .short: 3
        case .int: 4
        case .long: 5
        case .float: 6
        case .double: 7
        case .char: 8
        case .string: 9
        case .text: 10
        case .uri: 11
        case .bitmap: 12
        case .bundle: 13
        case .intent: 14
        case .colorStateList: 15
        case .icon: 16
        case .blendMode: 17
        }
    }

    static func hasNightMode(_ type: Int32) -> Bool {
        [4, 15, 16].contains(type)
    }

    init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        try self.init(type: type, from: &reader)
    }

    init(type: Int32, from reader: inout Parcel.Reader) throws {
        switch type {
        case 1: self = .bool(try reader.readBool())
        case 2: self = .byte(try reader.readByte())
        case 3: self = .short(Int16(truncatingIfNeeded: try reader.readInt32()))
        case 4: self = .int(try reader.readInt32())
        case 5: self = .long(try reader.readInt64())
        case 6: self = .float(try reader.readFloat())
        case 7: self = .double(try reader.readDouble())
        case 8: self = .char(UInt16(truncatingIfNeeded: try reader.readInt32()))
        case 9: self = .string(try reader.readString8())
        case 10: self = .text(try reader.readCharSequence())
        case 11: self = .uri(try reader.readPresent(Uri.self))
        case 12: self = .bitmap(try reader.readPresent(Bitmap.self))
        case 13: self = .bundle(try reader.readBundle())
        case 14: self = .intent(try reader.readPresent(Intent.self))
        case 15: self = .colorStateList(try reader.readPresent(ColorStateList.self))
        case 16: self = .icon(try reader.readPresent(Icon.self))
        case 17 where AndroidRelease.current >= .android12: self = .blendMode(try reader.readInt32())
        default: throw RemoteViewsError.unsupportedValueType(type)
        }
    }

    /// The value alone, without its type.
    func write(to parcel: inout Parcel) throws {
        switch self {
        case let .bool(value): parcel.append(value)
        case let .byte(value): parcel.append(byte: value)
        case let .short(value): parcel.append(Int32(value))
        case let .int(value): parcel.append(value)
        case let .long(value): parcel.append(value)
        case let .float(value): parcel.appendFloat(value)
        case let .double(value): parcel.appendDouble(value)
        case let .char(value): parcel.append(Int32(value))
        case let .string(value): parcel.appendString8(value)
        case let .text(value): parcel.appendCharSequence(value)
        case let .uri(value): try parcel.appendPresent(value)
        case let .bitmap(value): try parcel.appendPresent(value)
        case let .bundle(value): try parcel.appendBundle(value)
        case let .intent(value): try parcel.appendPresent(value)
        case let .colorStateList(value): try parcel.appendPresent(value)
        case let .icon(value): try parcel.appendPresent(value)
        case let .blendMode(value):
            guard AndroidRelease.current >= .android12 else { throw RemoteViewsError.unsupportedValueType(type) }
            parcel.append(value)
        }
    }
}

extension RemoteViews.Response {

    init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        pendingIntent = try reader.readOptionalPendingIntent()
        if release >= .android15 {
            if try reader.readBool() { fillIntent = try reader.readPresent(Intent.self) }
        } else if pendingIntent == nil {
            fillIntent = try reader.readPresent(Intent.self)
        }
        if release >= .android12 { interactionType = try reader.readInt32() }
        sharedViewIds = try reader.readInt32Array()
        sharedElementNames = try reader.readStringArray()
    }

    func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendStrongBinder(pendingIntent?.target)
        if release >= .android15 {
            parcel.append(fillIntent != nil)
            if let fillIntent { try parcel.appendPresent(fillIntent) }
        } else if pendingIntent == nil {
            try parcel.appendPresent(fillIntent)
        }
        if release >= .android12 { parcel.append(interactionType) }
        parcel.appendInt32Array(sharedViewIds)
        parcel.appendStringArray(sharedElementNames)
    }
}

extension RemoteViews.TextDrawables {

    init(from reader: inout Parcel.Reader) throws {
        if try reader.readInt32() != 0 {
            self = .icons(
                try reader.readPresent(Icon.self), try reader.readPresent(Icon.self),
                try reader.readPresent(Icon.self), try reader.readPresent(Icon.self)
            )
        } else {
            self = .resources(
                try reader.readInt32(), try reader.readInt32(), try reader.readInt32(), try reader.readInt32()
            )
        }
    }

    func write(to parcel: inout Parcel) throws {
        switch self {
        case let .icons(first, second, third, fourth):
            parcel.append(Int32(1))
            for icon in [first, second, third, fourth] { try parcel.appendPresent(icon) }
        case let .resources(first, second, third, fourth):
            parcel.append(Int32(0))
            for id in [first, second, third, fourth] { parcel.append(id) }
        }
    }
}

extension Parcel.Reader {

    /// `PendingIntent.readPendingIntentOrNullFromParcel`, where a null binder
    /// is no intent.
    mutating func readOptionalPendingIntent() throws -> PendingIntent? {
        try readStrongBinder().map { PendingIntent(target: $0) }
    }
}
