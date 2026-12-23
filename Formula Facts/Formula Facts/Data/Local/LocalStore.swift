//
//  LocalStore.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@ModelActor
actor LocalStore {
    // Seasons

    func seasons() throws -> [Season] {
        let descriptor = FetchDescriptor<SeasonEntity>(sortBy: [SortDescriptor(\.year)])
        return try modelContext.fetch(descriptor).map { $0.toSeason() }
    }

    func save(seasons: [Season]) throws {
        for season in seasons {
            modelContext.insert(SeasonEntity(season))   // same year = update
        }
        try modelContext.save()
    }

    // Drivers

    func driversOfSeason(year: Int) throws -> [Driver] {
        guard let season = try findSeason(year: year) else { return [] }
        return season.drivers
            .map { $0.toDriver() }
            .sorted { $0.familyName < $1.familyName }
    }

    func save(drivers: [Driver], year: Int) throws {
        let season = try findOrCreateSeason(year: year)

        let stored = try drivers.map { try upsert($0) }

        season.drivers = stored   // assigned in place, so the old list is replaced
        try modelContext.save()
    }

    // Constructors

    func constructorsOfSeason(year: Int) throws -> [Constructor] {
        guard let season = try findSeason(year: year) else { return [] }
        return season.constructors
            .map { $0.toConstructor() }
            .sorted { $0.name < $1.name }
    }

    func save(constructors: [Constructor], year: Int) throws {
        let season = try findOrCreateSeason(year: year)

        let stored = try constructors.map { try upsert($0) }

        season.constructors = stored
        try modelContext.save()
    }

    // Races

    func races(year: Int) throws -> [GrandPrix] {
        let descriptor = FetchDescriptor<RaceEntity>(
            predicate: #Predicate { $0.season == year },
            sortBy: [SortDescriptor(\.round)]
        )
        return try modelContext.fetch(descriptor).map { $0.toGrandPrix() }
    }

    func race(year: Int, round: Int) throws -> GrandPrix? {
        let descriptor = FetchDescriptor<RaceEntity>(
            predicate: #Predicate { $0.season == year && $0.round == round }
        )
        return try modelContext.fetch(descriptor).first?.toGrandPrix()
    }

    func save(races: [GrandPrix]) throws {
        for race in races {
            modelContext.insert(RaceEntity(race))   // same season and round = update
        }
        try modelContext.save()
    }

    // Results

    func raceResults(year: Int, round: Int, kind: SessionKind) throws -> [RaceResult] {
        let kindRaw = kind.rawValue   // a predicate cannot use the enum case directly
        let descriptor = FetchDescriptor<RaceResultEntity>(
            predicate: #Predicate { $0.season == year && $0.round == round && $0.kindRaw == kindRaw },
            sortBy: [SortDescriptor(\.position)]
        )
        return try modelContext.fetch(descriptor).map { $0.toRaceResult() }
    }

    func qualifyingResults(year: Int, round: Int) throws -> [QualifyingResult] {
        let descriptor = FetchDescriptor<QualifyingResultEntity>(
            predicate: #Predicate { $0.season == year && $0.round == round }
        )
        // Drivers without a position go last.
        return try modelContext.fetch(descriptor)
            .map { $0.toQualifyingResult() }
            .sorted { ($0.position ?? .max) < ($1.position ?? .max) }
    }

    func save(raceResults: [RaceResult], year: Int, round: Int, kind: SessionKind) throws {
        for result in raceResults {
            // The driver and constructor must be stored objects before a result can point at them.
            let driver = try upsert(result.driver)
            let constructor = try result.constructor.map { try upsert($0) }
            modelContext.insert(RaceResultEntity(
                result, season: year, round: round, kind: kind,
                driver: driver, constructor: constructor
            ))
        }
        try modelContext.save()
    }

    func save(qualifyingResults: [QualifyingResult], year: Int, round: Int) throws {
        for result in qualifyingResults {
            let driver = try upsert(result.driver)
            let constructor = try result.constructor.map { try upsert($0) }
            modelContext.insert(QualifyingResultEntity(
                result, season: year, round: round,
                driver: driver, constructor: constructor
            ))
        }
        try modelContext.save()
    }

    // Standings

    func driverStandings(year: Int) throws -> [Standing] {
        let descriptor = FetchDescriptor<DriverStandingEntity>(
            predicate: #Predicate { $0.season == year },
            sortBy: [SortDescriptor(\.position)]
        )
        return try modelContext.fetch(descriptor).map { $0.toStanding() }
    }

    func constructorStandings(year: Int) throws -> [Standing] {
        let descriptor = FetchDescriptor<ConstructorStandingEntity>(
            predicate: #Predicate { $0.season == year },
            sortBy: [SortDescriptor(\.position)]
        )
        return try modelContext.fetch(descriptor).map { $0.toStanding() }
    }

    func save(driverStandings: [Standing], year: Int) throws {
        for standing in driverStandings {
            guard let driver = standing.driver else { continue }
            let storedDriver = try upsert(driver)
            let teams = try (standing.constructors ?? []).map { try upsert($0) }

            // The team list is an array, so an existing row has to be changed in place.
            let entity: DriverStandingEntity
            if let existing = try findDriverStanding(year: year, position: standing.position) {
                entity = existing
            } else {
                entity = DriverStandingEntity(standing, season: year, driver: storedDriver)
                modelContext.insert(entity)
            }
            entity.update(from: standing, driver: storedDriver, constructors: teams)
        }
        try modelContext.save()
    }

    func save(constructorStandings: [Standing], year: Int) throws {
        for standing in constructorStandings {
            guard let constructor = standing.constructor else { continue }
            modelContext.insert(ConstructorStandingEntity(
                standing, season: year, constructor: try upsert(constructor)
            ))
        }
        try modelContext.save()
    }

    // Find-or-create

    /// Updates the stored driver, or inserts it, and returns the stored object.
    private func upsert(_ driver: Driver) throws -> DriverEntity {
        if let entity = try findDriver(id: driver.id) {
            entity.update(from: driver)
            return entity
        }
        let entity = DriverEntity(driver)
        modelContext.insert(entity)
        return entity
    }

    private func upsert(_ constructor: Constructor) throws -> ConstructorEntity {
        if let entity = try findConstructor(id: constructor.id) {
            entity.update(from: constructor)
            return entity
        }
        let entity = ConstructorEntity(constructor)
        modelContext.insert(entity)
        return entity
    }

    // Lookups

    private func findSeason(year: Int) throws -> SeasonEntity? {
        let descriptor = FetchDescriptor<SeasonEntity>(predicate: #Predicate { $0.year == year })
        return try modelContext.fetch(descriptor).first
    }

    private func findOrCreateSeason(year: Int) throws -> SeasonEntity {
        if let existing = try findSeason(year: year) { return existing }
        let season = SeasonEntity(year: year, url: nil)
        modelContext.insert(season)
        return season
    }

    private func findDriver(id: String) throws -> DriverEntity? {
        let descriptor = FetchDescriptor<DriverEntity>(predicate: #Predicate { $0.driverId == id })
        return try modelContext.fetch(descriptor).first
    }

    private func findConstructor(id: String) throws -> ConstructorEntity? {
        let descriptor = FetchDescriptor<ConstructorEntity>(predicate: #Predicate { $0.constructorId == id })
        return try modelContext.fetch(descriptor).first
    }

    private func findDriverStanding(year: Int, position: Int) throws -> DriverStandingEntity? {
        let descriptor = FetchDescriptor<DriverStandingEntity>(
            predicate: #Predicate { $0.season == year && $0.position == position }
        )
        return try modelContext.fetch(descriptor).first
    }
}
