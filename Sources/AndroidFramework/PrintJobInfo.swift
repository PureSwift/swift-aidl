import Binder

/// `android.print.PrintJobInfo`: the state and settings of a print job.
///
/// Matches `PrintJobInfo.writeToParcel`, the same from Android 11 through 16.
/// Its job ID, printer ID, attributes and document info are written with
/// `writeParcelable`, behind their Java class names.
public struct PrintJobInfo: BinderParcelable, Equatable, Sendable {

    public var id: PrintJobId?
    public var label: String?
    public var printerId: PrinterId?
    public var printerName: String?

    /// `STATE_*`: `1` created through `7` canceled.
    public var state: Int32 = 0

    /// The UID of the app that created the job.
    public var appId: Int32 = 0

    public var tag: String?

    /// When the job was created, in milliseconds since 1970.
    public var creationTime: Int64 = 0

    public var copies: Int32 = 0

    /// The pages to print; `[PageRange.allPages]` for all of them.
    public var pageRanges: [PageRange]?

    public var attributes: PrintAttributes?
    public var documentInfo: PrintDocumentInfo?

    /// Progress from `0` to `1`, or `-1` when unknown.
    public var progress: Float = -1

    public var status: String?
    public var statusRes: Int32 = 0
    public var statusResAppPackageName: String?
    public var canceling = false
    public var advancedOptions: Bundle?

    public init(id: PrintJobId? = nil, label: String? = nil) {
        self.id = id
        self.label = label
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        id = try reader.readParcelable(PrintJobId.self)
        label = try reader.readString()
        printerId = try reader.readParcelable(PrinterId.self)
        printerName = try reader.readString()
        state = try reader.readInt32()
        appId = try reader.readInt32()
        tag = try reader.readString()
        creationTime = try reader.readInt64()
        copies = try reader.readInt32()
        pageRanges = try reader.readArray { reader -> PageRange? in try reader.readParcelable(PageRange.self) }?
            .compactMap { $0 }
        attributes = try reader.readParcelable(PrintAttributes.self)
        documentInfo = try reader.readParcelable(PrintDocumentInfo.self)
        progress = try reader.readFloat()
        status = try reader.readCharSequence()
        statusRes = try reader.readInt32()
        statusResAppPackageName = try reader.readCharSequence()
        canceling = try reader.readInt32() == 1
        advancedOptions = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(id)
        parcel.appendOptionalString(label)
        try parcel.appendParcelable(printerId)
        parcel.appendOptionalString(printerName)
        parcel.append(state)
        parcel.append(appId)
        parcel.appendOptionalString(tag)
        parcel.append(creationTime)
        parcel.append(copies)
        if let pageRanges {
            parcel.append(Int32(pageRanges.count))
            for range in pageRanges { try parcel.appendParcelable(range) }
        } else {
            parcel.append(Int32(-1))
        }
        try parcel.appendParcelable(attributes)
        try parcel.appendParcelable(documentInfo)
        parcel.appendFloat(progress)
        parcel.appendCharSequence(status)
        parcel.append(statusRes)
        parcel.appendCharSequence(statusResAppPackageName)
        parcel.append(canceling)
        try parcel.appendBundle(advancedOptions)
    }
}

/// `android.print.PageRange`: an inclusive range of zero-based page indexes.
///
/// Matches `PageRange.writeToParcel`: the start, then the end.
public struct PageRange: BinderParcelable, Hashable, Sendable {

    public var start: Int32
    public var end: Int32

    public init(start: Int32, end: Int32) {
        self.start = start
        self.end = end
    }

    /// `PageRange.ALL_PAGES`.
    public static let allPages = PageRange(start: 0, end: .max)

    public init(from reader: inout Parcel.Reader) throws {
        self.init(start: try reader.readInt32(), end: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(start)
        parcel.append(end)
    }
}

/// `android.print.PrintDocumentInfo`: what is being printed.
///
/// Matches `PrintDocumentInfo.writeToParcel`: the name as a `String16`, the
/// page count, the content type and the data size.
public struct PrintDocumentInfo: BinderParcelable, Hashable, Sendable {

    public var name: String?

    /// The number of pages, or `-1` when unknown.
    public var pageCount: Int32

    /// `CONTENT_TYPE_*`: `0` document, `1` photo, `-1` unknown.
    public var contentType: Int32

    /// The size of the document's data in bytes.
    public var dataSize: Int64

    public init(name: String?, pageCount: Int32 = -1, contentType: Int32 = 0, dataSize: Int64 = 0) {
        self.name = name
        self.pageCount = pageCount
        self.contentType = contentType
        self.dataSize = dataSize
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            name: try reader.readString(), pageCount: try reader.readInt32(),
            contentType: try reader.readInt32(), dataSize: try reader.readInt64()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(name)
        parcel.append(pageCount)
        parcel.append(contentType)
        parcel.append(dataSize)
    }
}

/// `android.print.PrintAttributes`: the media size, resolution, margins and
/// color and duplex modes to print with.
///
/// Matches `PrintAttributes.writeToParcel`: each of the media size,
/// resolution and minimum margins behind a presence marker, then the color
/// mode and the duplex mode.
public struct PrintAttributes: BinderParcelable, Hashable, Sendable {

    public var mediaSize: MediaSize?
    public var resolution: Resolution?
    public var minMargins: Margins?

    /// `COLOR_MODE_*`: `1` monochrome, `2` color.
    public var colorMode: Int32 = 0

    /// `DUPLEX_MODE_*`: `1` none, `2` long edge, `4` short edge.
    public var duplexMode: Int32 = 0

    public init() {}

    /// `PrintAttributes.MediaSize`, in thousandths of an inch.
    public struct MediaSize: Hashable, Sendable {
        public var id: String?
        public var label: String?
        public var packageName: String?
        public var widthMils: Int32
        public var heightMils: Int32
        public var labelResId: Int32

        public init(
            id: String?, label: String?, packageName: String? = nil, widthMils: Int32, heightMils: Int32,
            labelResId: Int32 = 0
        ) {
            self.id = id
            self.label = label
            self.packageName = packageName
            self.widthMils = widthMils
            self.heightMils = heightMils
            self.labelResId = labelResId
        }
    }

    /// `PrintAttributes.Resolution`, in dots per inch.
    public struct Resolution: Hashable, Sendable {
        public var id: String?
        public var label: String?
        public var horizontalDpi: Int32
        public var verticalDpi: Int32

        public init(id: String?, label: String?, horizontalDpi: Int32, verticalDpi: Int32) {
            self.id = id
            self.label = label
            self.horizontalDpi = horizontalDpi
            self.verticalDpi = verticalDpi
        }
    }

    /// `PrintAttributes.Margins`, in thousandths of an inch.
    public struct Margins: Hashable, Sendable {
        public var leftMils: Int32
        public var topMils: Int32
        public var rightMils: Int32
        public var bottomMils: Int32

        public init(leftMils: Int32, topMils: Int32, rightMils: Int32, bottomMils: Int32) {
            self.leftMils = leftMils
            self.topMils = topMils
            self.rightMils = rightMils
            self.bottomMils = bottomMils
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        if try reader.readInt32() != 0 {
            mediaSize = MediaSize(
                id: try reader.readString(), label: try reader.readString(), packageName: try reader.readString(),
                widthMils: try reader.readInt32(), heightMils: try reader.readInt32(), labelResId: try reader.readInt32()
            )
        }
        if try reader.readInt32() != 0 {
            resolution = Resolution(
                id: try reader.readString(), label: try reader.readString(),
                horizontalDpi: try reader.readInt32(), verticalDpi: try reader.readInt32()
            )
        }
        if try reader.readInt32() != 0 {
            minMargins = Margins(
                leftMils: try reader.readInt32(), topMils: try reader.readInt32(),
                rightMils: try reader.readInt32(), bottomMils: try reader.readInt32()
            )
        }
        colorMode = try reader.readInt32()
        duplexMode = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        if let mediaSize {
            parcel.append(Int32(1))
            parcel.appendOptionalString(mediaSize.id)
            parcel.appendOptionalString(mediaSize.label)
            parcel.appendOptionalString(mediaSize.packageName)
            parcel.append(mediaSize.widthMils)
            parcel.append(mediaSize.heightMils)
            parcel.append(mediaSize.labelResId)
        } else {
            parcel.append(Int32(0))
        }
        if let resolution {
            parcel.append(Int32(1))
            parcel.appendOptionalString(resolution.id)
            parcel.appendOptionalString(resolution.label)
            parcel.append(resolution.horizontalDpi)
            parcel.append(resolution.verticalDpi)
        } else {
            parcel.append(Int32(0))
        }
        if let minMargins {
            parcel.append(Int32(1))
            parcel.append(minMargins.leftMils)
            parcel.append(minMargins.topMils)
            parcel.append(minMargins.rightMils)
            parcel.append(minMargins.bottomMils)
        } else {
            parcel.append(Int32(0))
        }
        parcel.append(colorMode)
        parcel.append(duplexMode)
    }
}
