//
//  DefaultFormulaOneRepository.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 25..
//

import Foundation

final class DefaultFormulaOneRepository: FormulaOneRepository {
    private let service: FormulaService
    private let store: LocalStore

    init(service: FormulaService, store: LocalStore) {
        self.service = service
        self.store = store
    }

    func nextGrandPrix() -> DataStream<GrandPrix?> {
        makeStream { continuation in
            // nil = nothing sent yet, .some(nil) = sent "there is no next race"
            var sent: GrandPrix??
            let today = self.startOfToday

            for try await races in self.racesOfSeason(year: nil) {
                let next = races
                    .filter { $0.startTime >= today }
                    .min { $0.startTime < $1.startTime }

                if sent != .some(next) {
                    continuation.yield(next)
                    sent = .some(next)
                }
            }
        }
    }

    func previousGrandPrix() -> DataStream<GrandPrix> {
        makeStream { continuation in
            var sent: GrandPrix?
            let today = self.startOfToday

            func sendLatestPast(of races: [GrandPrix]) {
                let previous = races
                    .filter { $0.startTime < today }
                    .max { $0.startTime < $1.startTime }

                if let previous, previous != sent {
                    continuation.yield(previous)
                    sent = previous
                }
            }

            for try await races in self.racesOfSeason(year: nil) {
                sendLatestPast(of: races)
            }

            // no race yet this year: take the last one of the previous season
            if sent == nil {
                for try await races in self.racesOfSeason(year: self.currentYear - 1) {
                    sendLatestPast(of: races)
                }
            }
        }
    }

    func allSeasons() -> DataStream<[Season]> {
        cacheThenNetwork(
            local: {
                let seasons = try await self.store.seasons()
                return seasons.isEmpty ? nil : seasons      // nil = nothing cached
            },
            network: { try await self.service.seasons() },
            save: { try await self.store.save(seasons: $0) }
        )
    }

    func driverStandings(year: Int?) -> DataStream<[Standing]> {
        let storedYear = year ?? currentYear
        return cacheThenNetwork(
            local: {
                let standings = try await self.store.driverStandings(year: storedYear)
                return standings.isEmpty ? nil : standings
            },
            network: { try await self.service.driverStandings(year: year) },
            save: { try await self.store.save(driverStandings: $0, year: storedYear) }
        )
    }

    func constructorStandings(year: Int?) -> DataStream<[Standing]> {
        let storedYear = year ?? currentYear
        return cacheThenNetwork(
            local: {
                let standings = try await self.store.constructorStandings(year: storedYear)
                return standings.isEmpty ? nil : standings
            },
            network: { try await self.service.constructorStandings(year: year) },
            save: { try await self.store.save(constructorStandings: $0, year: storedYear) }
        )
    }

    func racesOfSeason(year: Int?) -> DataStream<[GrandPrix]> {
        let storedYear = year ?? currentYear
        return cacheThenNetwork(
            local: {
                let races = try await self.store.races(year: storedYear)
                return races.isEmpty ? nil : races
            },
            network: { try await self.service.racesOfSeason(year: year) },
            save: { try await self.store.save(races: $0) }      // each race knows its season
        )
    }

    func driversOfSeason(year: Int?) -> DataStream<[Driver]> {
        let storedYear = year ?? currentYear
        return cacheThenNetwork(
            local: {
                let drivers = try await self.store.driversOfSeason(year: storedYear)
                return drivers.isEmpty ? nil : drivers
            },
            network: { try await self.service.driversOfSeason(year: year) },
            save: { try await self.store.save(drivers: $0, year: storedYear) }
        )
    }

    func constructorsOfSeason(year: Int?) -> DataStream<[Constructor]> {
        let storedYear = year ?? currentYear
        return cacheThenNetwork(
            local: {
                let constructors = try await self.store.constructorsOfSeason(year: storedYear)
                return constructors.isEmpty ? nil : constructors
            },
            network: { try await self.service.constructorsOfSeason(year: year) },
            save: { try await self.store.save(constructors: $0, year: storedYear) }
        )
    }

    func raceResultsOfSeason(
        year: Int?,
        driverId: String?,
        constructorId: String?
    ) -> DataStream<[GrandPrix]> {
        let storedYear = year ?? currentYear
        return cacheThenNetwork(
            local: {
                let races = try await self.store.raceResultsOfSeason(
                    year: storedYear, driverId: driverId, constructorId: constructorId
                )
                return races.isEmpty ? nil : races
            },
            network: {
                try await self.service.raceResultsOfSeason(
                    year: year, driverId: driverId, constructorId: constructorId
                )
            },
            save: { try await self.store.save(results: $0) }
        )
    }

    func resultsOfGrandPrix(
        year: Int,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) -> DataStream<GrandPrix?> {
        cacheThenNetwork(
            local: {
                // the value is itself optional here: nil = nothing cached
                guard let grandPrix = try await self.store.grandPrixResults(
                    year: year, round: round, driverId: driverId, constructorId: constructorId
                ) else { return nil }
                return grandPrix
            },
            network: {
                try await self.fetchResults(
                    year: year, round: round, driverId: driverId, constructorId: constructorId
                )
            },
            save: { grandPrix in
                if let grandPrix {
                    try await self.store.save(results: [grandPrix])
                }
            }
        )
    }

    func seasonsOfDriver(_ driver: Driver) -> DataStream<[Season]> {
        cacheThenNetwork(
            local: {
                let seasons = try await self.store.seasonsOfDriver(id: driver.id)
                return seasons.isEmpty ? nil : seasons
            },
            network: { try await self.service.seasonsOfDriver(driver.id) },
            save: { try await self.store.save(seasons: $0, of: driver) },
            // Loading a season's drivers stores that single season for each of them
            showsStoredFirst: false
        )
    }

    func seasonsOfConstructor(_ constructor: Constructor) -> DataStream<[Season]> {
        cacheThenNetwork(
            local: {
                let seasons = try await self.store.seasonsOfConstructor(id: constructor.id)
                return seasons.isEmpty ? nil : seasons
            },
            network: { try await self.service.seasonsOfConstructor(constructor.id) },
            save: { try await self.store.save(seasons: $0, of: constructor) },
            showsStoredFirst: false
        )
    }

    // One weekend is three requests, joined into one value
    private func fetchResults(
        year: Int,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix? {
        let raceResponse = try await service.raceResults(
            year: year, round: round, driverId: driverId, constructorId: constructorId
        )
        let sprintResponse = try await service.sprintResults(
            year: year, round: round, driverId: driverId, constructorId: constructorId
        )
        let qualifyingResponse = try await service.qualifyingResults(
            year: year, round: round, driverId: driverId, constructorId: constructorId
        )

        var grandPrix = raceResponse ?? sprintResponse ?? qualifyingResponse
        grandPrix?.sprintResults = sprintResponse?.sprintResults
        grandPrix?.qualifyingResults = qualifyingResponse?.qualifyingResults
        return grandPrix
    }

    private var currentYear: Int {
        Calendar.current.component(.year, from: .now)
    }

    private var startOfToday: Date {
        Calendar.current.startOfDay(for: .now)
    }

    // Runs `body` in a task and ends the stream when it returns or throws
    private func makeStream<Value: Sendable>(
        _ body: @escaping (DataStream<Value>.Continuation) async throws -> Void
    ) -> DataStream<Value> {
        DataStream { continuation in
            let task = Task {
                do {
                    try await body(continuation)
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private func cacheThenNetwork<Value: Equatable & Sendable>(
        local: @escaping () async throws -> Value?,
        network: @escaping () async throws -> Value,
        save: @escaping (Value) async throws -> Void,
        // false if the stored data may be only a part, which then serves as a fallback only
        showsStoredFirst: Bool = true
    ) -> DataStream<Value> {
        DataStream { continuation in
            let task = Task {
                var cached: Value?
                var shown: Value?
                do {
                    cached = try await local()
                    if let cached, showsStoredFirst {
                        continuation.yield(cached)
                        shown = cached
                    }

                    let fresh = try await network()
                    try await save(fresh)

                    let updated = try await local() ?? fresh
                    if updated != shown {
                        continuation.yield(updated)
                    }
                    continuation.finish()
                } catch {
                    if let cached, shown == nil {
                        continuation.yield(cached)
                    }
                    // with cached data on screen, end quietly
                    continuation.finish(throwing: cached == nil ? error : nil)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
