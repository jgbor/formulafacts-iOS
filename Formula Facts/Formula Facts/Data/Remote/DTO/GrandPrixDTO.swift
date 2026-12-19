import Foundation

struct GrandPrixDTO: Decodable {
    let season: String
    let round: String
    let url: String?
    let raceName: String
    let circuit: CircuitDTO?
    let date: String
    let time: String?

    let raceResults: [RaceResultDTO]?
    let qualifyingResults: [QualifyingResultDTO]?
    let sprintResults: [RaceResultDTO]?

    let firstPractice: StartTimeDTO?
    let secondPractice: StartTimeDTO?
    let thirdPractice: StartTimeDTO?
    let sprint: StartTimeDTO?
    let qualifying: StartTimeDTO?
    let sprintQualifying: StartTimeDTO?
    let sprintShootout: StartTimeDTO?

    enum CodingKeys: String, CodingKey {
        case season, round, url, raceName, date, time
        case circuit = "Circuit"
        case raceResults = "Results"
        case qualifyingResults = "QualifyingResults"
        case sprintResults = "SprintResults"
        case firstPractice = "FirstPractice"
        case secondPractice = "SecondPractice"
        case thirdPractice = "ThirdPractice"
        case sprint = "Sprint"
        case qualifying = "Qualifying"
        case sprintQualifying = "SprintQualifying"
        case sprintShootout = "SprintShootout"
    }
}
