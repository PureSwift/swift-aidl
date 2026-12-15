import Binder
import SystemPackage

/// `android.service.notification.NotificationRankingUpdate`: the rankings of
/// the notifications a listener can see, in order.
///
/// Matches `NotificationRankingUpdate.writeToParcel` for
/// ``AndroidRelease/current``. Through Android 14 it is a `RankingMap` written
/// with `writeParcelable`: a count and each ranking. Android 15 and 16 put
/// that in shared memory, followed by the suggested actions, whose intents
/// cannot be in shared memory, as a bundle of lists by ranking key.
///
/// Both forms are read on every release, and the shared memory is copied and
/// closed. Only the form used through Android 14 is written: from Android 15
/// writing throws ``NotificationRankingUpdateError/sharedMemoryUnsupported``.
/// Only the system sends these, so a listener has no need to.
public struct NotificationRankingUpdate: BinderParcelable, Equatable, Sendable {

    public var rankings: [NotificationListenerService.Ranking]

    public init(_ rankings: [NotificationListenerService.Ranking] = []) {
        self.rankings = rankings
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        var peek = reader
        guard try peek.readString() == SharedMemory.javaClassName else {
            rankings = try Self.readRankingMap(from: &reader)
            return
        }
        guard let memory = try reader.readParcelable(SharedMemory.self) else { return }
        defer { try? memory.close() }
        var contents = Parcel()
        contents.appendRaw(try SharedMemory.copy(memory.fileDescriptor, count: Int(try memory.size())))
        var map = contents.reader()
        rankings = try Self.readRankingMap(from: &map)
        let actions = try Self.readSmartActions(from: &reader)
        for index in rankings.indices {
            // As in Java, a ranking without any has none rather than an empty list.
            rankings[index].smartActions = rankings[index].key.flatMap { actions[$0] }
        }
    }

    public func write(to parcel: inout Parcel) throws {
        guard AndroidRelease.current < .android15 else {
            throw NotificationRankingUpdateError.sharedMemoryUnsupported
        }
        parcel.append(Self.rankingMapClass)
        parcel.append(Int32(rankings.count))
        for ranking in rankings { try ranking.write(to: &parcel) }
    }

    static let rankingMapClass = "android.service.notification.NotificationListenerService$RankingMap"

    /// `readParcelable` of a `RankingMap`.
    private static func readRankingMap(
        from reader: inout Parcel.Reader
    ) throws -> [NotificationListenerService.Ranking] {
        guard let name = try reader.readString() else { return [] }
        guard name == rankingMapClass else { throw ParcelableClassError(expected: rankingMapClass, actual: name) }
        return try reader.readArray { try NotificationListenerService.Ranking(from: &$0) } ?? []
    }

    /// The bundle of suggested actions, read in place to keep their intents,
    /// which ``Bundle`` would lose.
    private static func readSmartActions(from reader: inout Parcel.Reader) throws -> [String: [Notification.Action]] {
        let length = try reader.readInt32()
        guard length > 0 else { return [:] }
        let magic = try reader.readInt32()
        guard magic == Bundle.magic else { throw ParcelError.invalidLength(magic) }
        var actions: [String: [Notification.Action]] = [:]
        _ = try reader.readArray { reader in
            guard let key = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            let type = try reader.readInt32()
            guard type == Bundle.Value.listType else { throw ParcelError.invalidLength(type) }
            _ = try reader.readInt32()  // the list's length
            actions[key] = try reader.readParcelableList(Notification.Action.self)
        }
        return actions
    }
}

/// A ``NotificationRankingUpdate`` that cannot be written.
public enum NotificationRankingUpdateError: Error, Equatable, Sendable {

    /// Android 15 and later send rankings in shared memory.
    case sharedMemoryUnsupported
}

private extension SharedMemory {

    /// The region's size, where seeking to its end stops.
    func size() throws -> Int64 {
        try fileDescriptor.seek(offset: 0, from: .end)
    }
}
