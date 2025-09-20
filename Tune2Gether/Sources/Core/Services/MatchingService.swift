import Foundation

public actor MatchingService {
    public init() {}
    // Pure function does not touch actor-isolated state, safe to mark nonisolated
    nonisolated public func compatibility(_ a: UserProfile, _ b: UserProfile) -> MatchResult {
        let genresA = Set(a.genres)
        let genresB = Set(b.genres)
        let sharedGenres = Array(genresA.intersection(genresB)).sorted()
        let sharedArtists = Array(Set(a.topArtists.map { $0.id }).intersection(Set(b.topArtists.map { $0.id })).compactMap { id in
            a.topArtists.first(where: { $0.id == id }) ?? b.topArtists.first(where: { $0.id == id })
        })
        let genreScore = sharedGenres.isEmpty ? 0 : Double(sharedGenres.count) / Double((genresA.union(genresB)).count)
        let vectorScore: Double = {
            guard let va = a.tasteVector?.dimensions, let vb = b.tasteVector?.dimensions else { return 0 }
            let keys = Set(va.keys).union(Set(vb.keys))
            var dot = 0.0, magA = 0.0, magB = 0.0
            for k in keys { let x = va[k] ?? 0; let y = vb[k] ?? 0; dot += x*y; magA += x*x; magB += y*y }
            return (magA == 0 || magB == 0) ? 0 : dot / (sqrt(magA) * sqrt(magB))
        }()
        let artistScore = sharedArtists.isEmpty ? 0 : min(1.0, Double(sharedArtists.count) / 10.0)
        let score = (0.4 * genreScore + 0.4 * vectorScore + 0.2 * artistScore) * 100
        return MatchResult(userA: a.id, userB: b.id, score: score, sharedGenres: sharedGenres, sharedArtists: sharedArtists)
    }
}

public struct GroupMatchSummary: Sendable, Codable {
    public let memberIDs: [String]
    public let averagePairwiseScore: Double
    public let sharedGenres: [String]
    public let dominantGenres: [String]
    public init(memberIDs: [String], averagePairwiseScore: Double, sharedGenres: [String], dominantGenres: [String]) {
        self.memberIDs = memberIDs
        self.averagePairwiseScore = averagePairwiseScore
        self.sharedGenres = sharedGenres
        self.dominantGenres = dominantGenres
    }
}

public actor GroupMatchingService {
    private let matchingService: MatchingService
    public init(matchingService: MatchingService) { self.matchingService = matchingService }
    public func groupSummary(_ users: [UserProfile]) -> GroupMatchSummary {
        let ids = users.map { $0.id }
        // Pairwise scores
        var total = 0.0; var count = 0
        for i in 0..<users.count { for j in i+1..<users.count { total += matchingService.compatibility(users[i], users[j]).score; count += 1 } }
        let avg = count == 0 ? 0 : total / Double(count)
        let genreSets = users.map { Set($0.genres) }
        let shared = genreSets.reduce(genreSets.first ?? []) { $0.intersection($1) }
        var freq: [String: Int] = [:]
        for g in users.flatMap({ $0.genres }) { freq[g, default: 0] += 1 }
        let dominant = freq.sorted { $0.value > $1.value }.prefix(8).map { $0.key }
        return GroupMatchSummary(memberIDs: ids, averagePairwiseScore: avg, sharedGenres: Array(shared), dominantGenres: dominant)
    }
}

public actor GroupEventRecommendationService {
    public init() {}
    public func recommendEvents(for group: GroupMatchSummary, from events: [Event], limit: Int = 10) -> [Event] {
        let shared = Set(group.sharedGenres)
        // Score events by shared genre overlap + presence of dominant genres
        func score(_ event: Event) -> Double {
            let evGenres = Set(event.genres)
            let overlap = Double(shared.intersection(evGenres).count)
            let dominantBoost = Double(Set(group.dominantGenres).intersection(evGenres).count) * 0.5
            return overlap + dominantBoost
        }
        return events.sorted { score($0) > score($1) }.prefix(limit).filter { score($0) > 0 }
    }
}
