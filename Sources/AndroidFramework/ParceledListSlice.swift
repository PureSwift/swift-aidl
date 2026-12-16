import Binder

/// `android.content.pm.ParceledListSlice`: a list of parcelables of one
/// class, too long, possibly, for a single transaction.
///
/// Matches `BaseParceledListSlice.writeToParcel`:
///
/// 1. the element count, as an `int32`;
/// 2. when there are elements, the Java class name of the first, as a
///    `String16`;
/// 3. `1` and each element's own fields, for as many elements as fit before
///    the parcel reaches 64 KB;
/// 4. when some did not fit, `0` and a retriever binder. Transaction `1` to it,
///    sent with the next index, replies with a success status and more
///    elements in the same `1`-prefixed form, ending with `0` while some are
///    still left.
///
/// AIDL rarely says what a slice holds, and its elements carry no length, so a
/// received slice keeps the rest of its parcel undecoded until
/// ``elements(as:)`` is told the element type. That call is also where the
/// retriever is asked for the elements that did not fit. A slice therefore has
/// to be the last value read from its parcel; the generator enforces that.
///
/// A parcelable that holds a slice among its fields knows the element type,
/// and reads it with ``init(from:elementType:)`` instead, which decodes the
/// elements in place so the fields after it can be read.
///
/// `com.android.modules.utils.ParceledListSlice` has the same layout and maps
/// to this type too.
public struct ParceledListSlice: BinderParcelable, Sendable {

    /// The number of elements.
    public let count: Int

    /// The Java class of the elements, or `nil` for an empty slice.
    public let elementClassName: String?

    private let storage: Storage

    /// A slice to send, holding `elements`.
    public init<Element: JavaParcelable>(_ elements: [Element]) {
        self.count = elements.count
        self.elementClassName = elements.isEmpty ? nil : Element.javaClassName
        self.storage = .elements(elements)
    }

    /// An empty slice.
    public init() {
        self.init([Bundle]())
    }

    /// Decode the elements as `Element`, asking the sender's retriever for any
    /// that did not fit in the original parcel.
    ///
    /// Throws ``ParceledListSliceError/wrongElementType(expected:actual:)`` when
    /// the slice holds another class.
    public func elements<Element: JavaParcelable>(as type: Element.Type) async throws -> [Element] {
        guard count > 0 else { return [] }
        guard elementClassName == Element.javaClassName else {
            throw ParceledListSliceError.wrongElementType(expected: Element.javaClassName, actual: elementClassName)
        }
        switch storage {
        case let .elements(elements):
            return try Self.cast(elements, to: Element.self)
        case let .partial(inline, retriever):
            var elements = try Self.cast(inline, to: Element.self)
            try await Self.retrieve(into: &elements, count: count, from: retriever)
            return elements
        case var .received(reader):
            var elements: [Element] = []
            try Self.readElements(into: &elements, count: count, from: &reader)
            guard elements.count < count else { return elements }
            guard let retriever = try reader.readStrongBinder() else {
                throw ParceledListSliceError.missingRetriever
            }
            try await Self.retrieve(into: &elements, count: count, from: retriever)
            return elements
        }
    }

    /// The elements read in place, without asking the retriever: all of them
    /// when ``isComplete``, otherwise those that fit in the parcel.
    ///
    /// Empty for a slice read with ``init(from:)``, whose elements are not
    /// decoded until ``elements(as:)``.
    public func inlineElements<Element: JavaParcelable>(as type: Element.Type) throws -> [Element] {
        switch storage {
        case let .elements(elements), let .partial(elements, _):
            return try Self.cast(elements, to: Element.self)
        case .received:
            return []
        }
    }

    /// Whether every element is held here, so none has to be asked of the
    /// sender's retriever. A slice read with ``init(from:)`` is not.
    public var isComplete: Bool {
        if case .elements = storage { true } else { false }
    }

    /// Read a slice of `Element` in place, as `BaseParceledListSlice`'s
    /// constructor does, leaving `reader` after it.
    ///
    /// Elements that fit in the parcel are decoded now. For the rest, the
    /// sender's retriever is kept, and ``elements(as:)`` asks it for them. A
    /// slice read whole can be written again.
    ///
    /// Throws ``ParceledListSliceError/wrongElementType(expected:actual:)``
    /// when the slice holds another class, whose elements cannot be skipped.
    public init<Element: JavaParcelable>(from reader: inout Parcel.Reader, elementType: Element.Type) throws {
        let count = try reader.readInt32()
        guard count > 0 else {
            self.count = 0
            self.elementClassName = nil
            self.storage = .elements([Element]())
            return
        }
        let name = try reader.readString()
        guard name == Element.javaClassName else {
            throw ParceledListSliceError.wrongElementType(expected: Element.javaClassName, actual: name)
        }
        var elements: [Element] = []
        try Self.readElements(into: &elements, count: Int(count), from: &reader)
        self.count = Int(count)
        self.elementClassName = name
        if elements.count < count {
            guard let retriever = try reader.readStrongBinder() else {
                throw ParceledListSliceError.missingRetriever
            }
            self.storage = .partial(elements, retriever: retriever)
        } else {
            self.storage = .elements(elements)
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        self.count = Int(count)
        if count > 0 {
            guard let name = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            self.elementClassName = name
        } else {
            self.elementClassName = nil
        }
        self.storage = .received(reader)
        // The elements cannot be skipped without their type: they are read
        // from the copy kept above, and the rest of the parcel is theirs.
        _ = try reader.read(count: reader.remaining & ~3)
    }

    /// Writes the elements inline up to 64 KB and hosts a retriever in this
    /// process for the rest.
    ///
    /// A received slice cannot be written again: decode it with
    /// ``elements(as:)`` and send a new slice.
    public func write(to parcel: inout Parcel) throws {
        guard case let .elements(elements) = storage else {
            throw ParceledListSliceError.notWritable
        }
        parcel.append(Int32(elements.count))
        guard let elementClassName else { return }
        parcel.append(elementClassName)
        let inline = try Self.writeElements(elements, from: 0, to: &parcel)
        if inline < elements.count {
            parcel.append(Int32(0))
            parcel.appendStrongBinder(Retriever(elements))
        }
    }

    /// `IBinder.getSuggestedMaxIpcSizeBytes()`: elements stop being written
    /// once the parcel reaches this size.
    static let maximumInlineSize = 64 * 1024

    /// `FIRST_CALL_TRANSACTION`, the retriever's only transaction.
    static let retrieveTransaction: UInt32 = 1

    private enum Storage: Sendable {
        /// Elements to send.
        case elements([any JavaParcelable])

        /// A received slice, positioned at its first element's marker.
        case received(Parcel.Reader)

        /// A slice read in place whose remaining elements are with the
        /// sender's retriever.
        case partial([any JavaParcelable], retriever: any IBinder)
    }
}

/// Why a ``ParceledListSlice`` could not be read or written.
public enum ParceledListSliceError: Error, Equatable, Sendable {

    /// The slice holds elements of another Java class.
    case wrongElementType(expected: String, actual: String?)

    /// Elements were left for a retriever, but the parcel has no binder.
    case missingRetriever

    /// The retriever stopped sending elements before the count was reached.
    case incomplete(received: Int, expected: Int)

    /// The slice was received; only one built from elements can be written.
    case notWritable
}

// MARK: - Slices among fields

extension ParceledListSlice {

    /// The class `Parcel.writeParcelable` names for a slice.
    static let className = "android.content.pm.ParceledListSlice"
}

extension Parcel.Reader {

    /// `readParcelable` of a slice of `Element`: those that fit in the parcel,
    /// and the slice itself when the sender still has others.
    mutating func readParcelableSlice<Element: JavaParcelable>(
        _ type: Element.Type
    ) throws -> (elements: [Element], incomplete: ParceledListSlice?) {
        let className = try readString()
        guard className == ParceledListSlice.className else {
            throw ParcelableClassError(expected: ParceledListSlice.className, actual: className ?? "null")
        }
        let slice = try ParceledListSlice(from: &self, elementType: type)
        return (try slice.inlineElements(as: type), slice.isComplete ? nil : slice)
    }
}

extension Parcel {

    /// `writeParcelable` of a slice of `elements`.
    mutating func appendParcelableSlice(_ elements: [some JavaParcelable]) throws {
        append(ParceledListSlice.className)
        try ParceledListSlice(elements).write(to: &self)
    }
}

private extension ParceledListSlice {

    static func cast<Element: JavaParcelable>(_ elements: [any JavaParcelable], to _: Element.Type) throws -> [Element] {
        try elements.map {
            guard let element = $0 as? Element else {
                throw ParceledListSliceError.wrongElementType(
                    expected: Element.javaClassName, actual: type(of: $0).javaClassName
                )
            }
            return element
        }
    }

    /// Ask `retriever` for elements from the next index until there are
    /// `count`.
    static func retrieve<Element: JavaParcelable>(
        into elements: inout [Element], count: Int, from retriever: any IBinder
    ) async throws {
        while elements.count < count {
            var request = Parcel()
            request.append(Int32(elements.count))
            let reply = try await retriever.transact(code: retrieveTransaction, data: request, flags: [])
            var replyReader = reply.reader()
            try replyReader.readException()
            let before = elements.count
            try readElements(into: &elements, count: count, from: &replyReader)
            guard elements.count > before else {
                throw ParceledListSliceError.incomplete(received: elements.count, expected: count)
            }
        }
    }

    /// Read `1`-prefixed elements until a `0` or the count.
    static func readElements<Element: JavaParcelable>(
        into elements: inout [Element], count: Int, from reader: inout Parcel.Reader
    ) throws {
        while elements.count < count, try reader.readInt32() != 0 {
            elements.append(try Element(from: &reader))
        }
    }

    /// Write `1`-prefixed elements from `start` while the parcel is under the
    /// inline limit, then `0` if any are left. Returns the next index.
    static func writeElements(
        _ elements: [any JavaParcelable], from start: Int, to parcel: inout Parcel
    ) throws -> Int {
        var index = start
        while index < elements.count, parcel.bytes.count < maximumInlineSize {
            parcel.append(Int32(1))
            try elements[index].write(to: &parcel)
            index += 1
        }
        return index
    }

    /// The binder `BaseParceledListSlice` hosts for elements that did not fit.
    final class Retriever: BinderStub, @unchecked Sendable {

        let elements: [any JavaParcelable]

        init(_ elements: [any JavaParcelable]) {
            self.elements = elements
            super.init(descriptor: "")
        }

        override func onTransact(
            code: UInt32, data: inout Parcel.Reader, reply: inout Parcel, flags: TransactionFlags
        ) async throws -> Bool {
            guard code == ParceledListSlice.retrieveTransaction else {
                return try await super.onTransact(code: code, data: &data, reply: &reply, flags: flags)
            }
            let start = try data.readInt32()
            guard start >= 0, Int(start) <= elements.count else { throw ParcelError.invalidLength(start) }
            reply.writeNoException()
            let next = try ParceledListSlice.writeElements(elements, from: Int(start), to: &reply)
            if next < elements.count { reply.append(Int32(0)) }
            return true
        }
    }
}
