//
//  FormulaService.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 21..
//

import Foundation

protocol FormulaService {
    func driverStandings(year: Int?) async throws -> [Standing]

    func constructorStandings(year: Int?) async throws -> [Standing]

    func driverStandingOfDriver(year: Int, driverId: String) async throws -> Standing?

    func constructorStandingOfConstructor(year: Int, constructorId: String) async throws -> Standing?

    func racesOfSeason(year: Int?) async throws -> [GrandPrix]

    func seasons() async throws -> [Season]

    func seasonsOfDriver(_ driverId: String) async throws -> [Season]

    func seasonsOfConstructor(_ constructorId: String) async throws -> [Season]

    func driversOfSeason(year: Int?) async throws -> [Driver]

    func constructorsOfSeason(year: Int?) async throws -> [Constructor]

    func raceResults(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix?

    func raceResultsOfSeason(
        year: Int?,
        driverId: String?,
        constructorId: String?
    ) async throws -> [GrandPrix]

    func qualifyingResults(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix?

    func sprintResults(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix?
}

extension FormulaService {
    func driverStandings() async throws -> [Standing] {
        try await driverStandings(year: nil)
    }

    func constructorStandings() async throws -> [Standing] {
        try await constructorStandings(year: nil)
    }

    func racesOfSeason() async throws -> [GrandPrix] {
        try await racesOfSeason(year: nil)
    }

    func driversOfSeason() async throws -> [Driver] {
        try await driversOfSeason(year: nil)
    }

    func constructorsOfSeason() async throws -> [Constructor] {
        try await constructorsOfSeason(year: nil)
    }

    func raceResults(year: Int?, round: Int) async throws -> GrandPrix? {
        try await raceResults(year: year, round: round, driverId: nil, constructorId: nil)
    }

    func qualifyingResults(year: Int?, round: Int) async throws -> GrandPrix? {
        try await qualifyingResults(year: year, round: round, driverId: nil, constructorId: nil)
    }

    func sprintResults(year: Int?, round: Int) async throws -> GrandPrix? {
        try await sprintResults(year: year, round: round, driverId: nil, constructorId: nil)
    }
}
