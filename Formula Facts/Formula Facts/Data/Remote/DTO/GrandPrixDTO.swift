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

    func toGrandPrix() throws -> GrandPrix {
        guard let parsedSeason = Int(season) else {
            throw MappingError.invalidNumber(season)
        }
        guard let parsedRound = Int(round) else {
            throw MappingError.invalidNumber(round)
        }
        guard let raceStart = ApiDate.parse(date: date, time: time) else {
            throw MappingError.invalidDate(date)
        }
        return GrandPrix(
            season: parsedSeason,
            round: parsedRound,
            name: raceName,
            url: url.flatMap { URL(string: $0) },
            circuit: circuit?.toCircuit(),
            startTime: raceStart,
            qualifyingTime: sessionTime(qualifying),
            sprintTime: sessionTime(sprint),
            firstPracticeTime: sessionTime(firstPractice),
            secondPracticeTime: sessionTime(secondPractice),
            thirdPracticeTime: sessionTime(thirdPractice),
            sprintQualifyingTime: sessionTime(sprintQualifying),
            sprintShootoutTime: sessionTime(sprintShootout),
            raceResults: try raceResults?.map { try $0.toRaceResult() },
            qualifyingResults: try qualifyingResults?.map { try $0.toQualifyingResult() },
            sprintResults: try sprintResults?.map { try $0.toRaceResult() }
        )
    }

    private func sessionTime(_ session: StartTimeDTO?) -> Date? {
        ApiDate.parse(date: session?.date, time: session?.time)
    }
}
