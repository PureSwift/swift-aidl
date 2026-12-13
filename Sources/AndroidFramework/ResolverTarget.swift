import Binder

/// `android.service.resolver.ResolverTarget`: the scores a resolver ranker
/// gives one app in the chooser.
///
/// Matches `ResolverTarget.writeToParcel`, unchanged from Android 11 through
/// 16: the recency, time spent, launch and chooser scores, then the
/// selection probability, each a `float`.
public struct ResolverTarget: BinderParcelable, Hashable, Sendable {

    public var recencyScore: Float
    public var timeSpentScore: Float
    public var launchScore: Float
    public var chooserScore: Float
    public var selectProbability: Float

    public init(
        recencyScore: Float = 0, timeSpentScore: Float = 0, launchScore: Float = 0, chooserScore: Float = 0,
        selectProbability: Float = 0
    ) {
        self.recencyScore = recencyScore
        self.timeSpentScore = timeSpentScore
        self.launchScore = launchScore
        self.chooserScore = chooserScore
        self.selectProbability = selectProbability
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            recencyScore: try reader.readFloat(), timeSpentScore: try reader.readFloat(),
            launchScore: try reader.readFloat(), chooserScore: try reader.readFloat(),
            selectProbability: try reader.readFloat()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        for score in [recencyScore, timeSpentScore, launchScore, chooserScore, selectProbability] {
            parcel.appendFloat(score)
        }
    }
}
