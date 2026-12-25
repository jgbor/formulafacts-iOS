import Foundation

nonisolated struct GrandPrix: Identifiable, Equatable, Hashable {
    let season: Int
    let round: Int
    let name: String
    let url: URL?
    let circuit: Circuit?
    let startTime: Date
    let qualifyingTime: Date?
    let sprintTime: Date?
    let firstPracticeTime: Date?
    let secondPracticeTime: Date?
    let thirdPracticeTime: Date?
    let sprintQualifyingTime: Date?
    let sprintShootoutTime: Date?

    // Results are loaded separately and attached later, so these are `var`
    // with a default. That also gives them a default value in the
    // generated initializer.
    var raceResults: [RaceResult]? = nil
    var qualifyingResults: [QualifyingResult]? = nil
    var sprintResults: [RaceResult]? = nil

    var id: String { "\(season)-\(round)" }
}
