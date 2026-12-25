nonisolated struct RaceResult: Identifiable, Equatable, Hashable {
    let position: Int
    let positionText: String
    let driver: Driver
    let constructor: Constructor?
    let startPosition: Int?
    let raceTime: String?
    let points: Double?
    let status: String?

    // A driver appears at most once in a session's results.
    var id: String { driver.id }
}
