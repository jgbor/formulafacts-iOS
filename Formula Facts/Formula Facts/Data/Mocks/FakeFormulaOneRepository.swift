//
//  FakeFormulaOneRepository.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 18..
//

#if DEBUG
import Foundation

/// Returns hard-coded data, for previews, tests and building the UI without a network.
final class FakeFormulaOneRepository: FormulaOneRepository {
    /// Pause between two emissions of the same stream. It imitates
    /// "stored value first, network update a bit later".
    var delay: Duration = .milliseconds(800)

    // MARK: - Grand Prix

    func nextGrandPrix() -> DataStream<GrandPrix?> {
        stream([Sample.nextGrandPrix])
    }

    func previousGrandPrix() -> DataStream<GrandPrix> {
        stream([Sample.previousGrandPrix])
    }

    func racesOfSeason(year: Int?) -> DataStream<[GrandPrix]> {
        stream([Sample.races])
    }

    func raceResultsOfSeason(
        year: Int?,
        driverId: String?,
        constructorId: String?
    ) -> DataStream<[GrandPrix]> {
        stream([[Sample.previousGrandPrix]])
    }

    func resultsOfGrandPrix(
        year: Int,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) -> DataStream<GrandPrix?> {
        stream([Sample.previousGrandPrix])
    }

    // MARK: - Standings
    // These emit twice: an older table first, then the updated one.

    func driverStandings(year: Int?) -> DataStream<[Standing]> {
        stream([
            Sample.driverStandings(pointsBehind: 25),
            Sample.driverStandings(pointsBehind: 0)
        ])
    }

    func constructorStandings(year: Int?) -> DataStream<[Standing]> {
        stream([
            Sample.constructorStandings(pointsBehind: 40),
            Sample.constructorStandings(pointsBehind: 0)
        ])
    }

    // MARK: - Seasons, drivers, constructors

    func allSeasons() -> DataStream<[Season]> {
        stream([Sample.seasons])
    }

    func driversOfSeason(year: Int?) -> DataStream<[Driver]> {
        stream([Sample.drivers])
    }

    func constructorsOfSeason(year: Int?) -> DataStream<[Constructor]> {
        stream([Sample.constructors])
    }

    func seasonsOfDriver(_ driver: Driver) -> DataStream<[Season]> {
        stream([Sample.seasons])
    }

    func seasonsOfConstructor(_ constructor: Constructor) -> DataStream<[Season]> {
        stream([Sample.seasons])
    }

    // MARK: - Helper

    /// Emits each value in order, waiting `delay` between them, then finishes.
    private func stream<Value>(_ values: [Value]) -> DataStream<Value> {
        let delay = delay
        return AsyncThrowingStream { continuation in
            let task = Task {
                for (index, value) in values.enumerated() {
                    if index > 0 {
                        try? await Task.sleep(for: delay)
                    }
                    continuation.yield(value)
                }
                continuation.finish()
            }
            // If the consumer stops listening, stop emitting.
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

// MARK: - Sample data

private enum Sample {
    private static func date(_ iso: String) -> Date {
        ISO8601DateFormatter().date(from: iso)!
    }

    private static func url(_ string: String) -> URL? {
        URL(string: string)
    }

    // Drivers

    static let verstappen = Driver(
        id: "max_verstappen", permanentNumber: 33, code: "VER",
        url: url("https://en.wikipedia.org/wiki/Max_Verstappen"),
        givenName: "Max", familyName: "Verstappen",
        dateOfBirth: date("1997-09-30T00:00:00Z"), nationality: "Dutch"
    )
    static let norris = Driver(
        id: "norris", permanentNumber: 4, code: "NOR",
        url: url("https://en.wikipedia.org/wiki/Lando_Norris"),
        givenName: "Lando", familyName: "Norris",
        dateOfBirth: date("1999-11-13T00:00:00Z"), nationality: "British"
    )
    static let leclerc = Driver(
        id: "leclerc", permanentNumber: 16, code: "LEC",
        url: url("https://en.wikipedia.org/wiki/Charles_Leclerc"),
        givenName: "Charles", familyName: "Leclerc",
        dateOfBirth: date("1997-10-16T00:00:00Z"), nationality: "Monegasque"
    )
    static let piastri = Driver(
        id: "piastri", permanentNumber: 81, code: "PIA",
        url: url("https://en.wikipedia.org/wiki/Oscar_Piastri"),
        givenName: "Oscar", familyName: "Piastri",
        dateOfBirth: date("2001-04-06T00:00:00Z"), nationality: "Australian"
    )

    static let drivers = [verstappen, norris, leclerc, piastri]

    // Constructors

    static let redBull = Constructor(
        id: "red_bull", url: url("https://en.wikipedia.org/wiki/Red_Bull_Racing"),
        name: "Red Bull", nationality: "Austrian"
    )
    static let mclaren = Constructor(
        id: "mclaren", url: url("https://en.wikipedia.org/wiki/McLaren"),
        name: "McLaren", nationality: "British"
    )
    static let ferrari = Constructor(
        id: "ferrari", url: url("https://en.wikipedia.org/wiki/Scuderia_Ferrari"),
        name: "Ferrari", nationality: "Italian"
    )

    static let constructors = [mclaren, ferrari, redBull]

    // Standings (sample numbers; `pointsBehind` makes an older version of the table)

    static func driverStandings(pointsBehind: Double) -> [Standing] {
        let rows: [(Driver, Constructor, Double, Int)] = [
            (verstappen, redBull, 437, 9),
            (norris, mclaren, 374, 4),
            (leclerc, ferrari, 356, 3),
            (piastri, mclaren, 292, 2)
        ]
        return rows.enumerated().map { index, row in
            Standing(
                position: index + 1,
                positionText: "\(index + 1)",
                points: row.2 - (index == 0 ? pointsBehind : 0),
                wins: row.3,
                driver: row.0,
                constructors: [row.1],
                constructor: nil
            )
        }
    }

    static func constructorStandings(pointsBehind: Double) -> [Standing] {
        let rows: [(Constructor, Double, Int)] = [
            (mclaren, 666, 6),
            (ferrari, 652, 5),
            (redBull, 589, 9)
        ]
        return rows.enumerated().map { index, row in
            Standing(
                position: index + 1,
                positionText: "\(index + 1)",
                points: row.1 - (index == 0 ? pointsBehind : 0),
                wins: row.2,
                driver: nil,
                constructors: nil,
                constructor: row.0
            )
        }
    }

    // Seasons

    static let seasons = (2022...2025).reversed().map { year in
        Season(year: year, url: url("https://en.wikipedia.org/wiki/\(year)_Formula_One_World_Championship"))
    }

    // Grand Prix

    static let yasMarina = Circuit(
        id: "yas_marina", name: "Yas Marina Circuit",
        url: url("https://en.wikipedia.org/wiki/Yas_Marina_Circuit"),
        country: "UAE", city: "Abu Dhabi"
    )
    static let albertPark = Circuit(
        id: "albert_park", name: "Albert Park Grand Prix Circuit",
        url: url("https://en.wikipedia.org/wiki/Albert_Park_Circuit"),
        country: "Australia", city: "Melbourne"
    )

    static let raceResults: [RaceResult] = [
        RaceResult(position: 1, positionText: "1", driver: norris, constructor: mclaren,
                   startPosition: 1, raceTime: "1:26:33.291", points: 25, status: "Finished"),
        RaceResult(position: 2, positionText: "2", driver: leclerc, constructor: ferrari,
                   startPosition: 3, raceTime: "+5.9", points: 18, status: "Finished"),
        RaceResult(position: 3, positionText: "3", driver: piastri, constructor: mclaren,
                   startPosition: 2, raceTime: "+9.2", points: 15, status: "Finished")
    ]

    static let qualifyingResults: [QualifyingResult] = [
        QualifyingResult(position: 1, number: 4, driver: norris, constructor: mclaren,
                         q1Time: "1:23.9", q2Time: "1:23.4", q3Time: "1:22.9"),
        QualifyingResult(position: 2, number: 81, driver: piastri, constructor: mclaren,
                         q1Time: "1:24.0", q2Time: "1:23.6", q3Time: "1:23.0"),
        QualifyingResult(position: 3, number: 16, driver: leclerc, constructor: ferrari,
                         q1Time: "1:24.1", q2Time: "1:23.5", q3Time: "1:23.1")
    ]

    static let previousGrandPrix = GrandPrix(
        season: 2024, round: 24, name: "Abu Dhabi Grand Prix",
        url: url("https://en.wikipedia.org/wiki/2024_Abu_Dhabi_Grand_Prix"),
        circuit: yasMarina,
        startTime: date("2024-12-08T13:00:00Z"),
        qualifyingTime: date("2024-12-07T14:00:00Z"),
        sprintTime: nil,
        firstPracticeTime: date("2024-12-06T09:30:00Z"),
        secondPracticeTime: date("2024-12-06T13:00:00Z"),
        thirdPracticeTime: date("2024-12-07T10:30:00Z"),
        sprintQualifyingTime: nil,
        sprintShootoutTime: nil,
        raceResults: raceResults,
        qualifyingResults: qualifyingResults
    )

    static let nextGrandPrix = GrandPrix(
        season: 2025, round: 1, name: "Australian Grand Prix",
        url: url("https://en.wikipedia.org/wiki/2025_Australian_Grand_Prix"),
        circuit: albertPark,
        startTime: date("2025-03-16T04:00:00Z"),
        qualifyingTime: date("2025-03-15T05:00:00Z"),
        sprintTime: nil,
        firstPracticeTime: date("2025-03-14T01:30:00Z"),
        secondPracticeTime: date("2025-03-14T05:00:00Z"),
        thirdPracticeTime: date("2025-03-15T01:30:00Z"),
        sprintQualifyingTime: nil,
        sprintShootoutTime: nil
    )

    static let races = [previousGrandPrix, nextGrandPrix]
}
#endif
