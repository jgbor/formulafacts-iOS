//
//  JolpicaService.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 21..
//

import Foundation

final class JolpicaService: FormulaService {
    private let client: JolpicaClient

    init(client: JolpicaClient = JolpicaClient()) {
        self.client = client
    }

    // MARK: - Standings

    func driverStandings(year: Int?) async throws -> [Standing] {
        let path = JolpicaPath.build(year: year, resource: "driverstandings")
        return try await standings(path: path) { $0.driverStandings }
    }

    func constructorStandings(year: Int?) async throws -> [Standing] {
        let path = JolpicaPath.build(year: year, resource: "constructorstandings")
        return try await standings(path: path) { $0.constructorStandings }
    }

    func driverStandingOfDriver(year: Int, driverId: String) async throws -> Standing? {
        let path = JolpicaPath.build(year: year, driverId: driverId, resource: "driverstandings")
        return try await standings(path: path) { $0.driverStandings }.first
    }

    func constructorStandingOfConstructor(year: Int, constructorId: String) async throws -> Standing? {
        let path = JolpicaPath.build(year: year, constructorId: constructorId, resource: "constructorstandings")
        return try await standings(path: path) { $0.constructorStandings }.first
    }

    // MARK: - Races and seasons

    func racesOfSeason(year: Int?) async throws -> [GrandPrix] {
        let path = JolpicaPath.build(year: year, resource: "races")
        return try await grandPrixList(path: path)
    }

    func seasons() async throws -> [Season] {
        try await seasonList(path: "seasons/")
    }

    func seasonsOfDriver(_ driverId: String) async throws -> [Season] {
        try await seasonList(path: "drivers/\(driverId)/seasons/")
    }

    func seasonsOfConstructor(_ constructorId: String) async throws -> [Season] {
        try await seasonList(path: "constructors/\(constructorId)/seasons/")
    }

    // MARK: - Drivers and constructors

    func driversOfSeason(year: Int?) async throws -> [Driver] {
        let path = JolpicaPath.build(year: year, resource: "drivers")
        let dtos = try await client.fetchAll(path: path) { $0.data.driverTable?.drivers ?? [] }
        return dtos.map { $0.toDriver() }
    }

    func constructorsOfSeason(year: Int?) async throws -> [Constructor] {
        let path = JolpicaPath.build(year: year, resource: "constructors")
        let dtos = try await client.fetchAll(path: path) { $0.data.constructorTable?.constructors ?? [] }
        return dtos.map { $0.toConstructor() }
    }

    // MARK: - Results

    func raceResults(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix? {
        try await singleGrandPrix(
            year: year, round: round, driverId: driverId, constructorId: constructorId,
            resource: "results"
        )
    }

    func raceResultsOfSeason(
        year: Int?,
        driverId: String?,
        constructorId: String?
    ) async throws -> [GrandPrix] {
        let path = JolpicaPath.build(
            year: year, driverId: driverId, constructorId: constructorId, resource: "results"
        )
        // The API pages by result rows, so one race can arrive split over two pages.
        return mergingSplitRaces(try await grandPrixList(path: path))
    }

    func qualifyingResults(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix? {
        try await singleGrandPrix(
            year: year, round: round, driverId: driverId, constructorId: constructorId,
            resource: "qualifying"
        )
    }

    func sprintResults(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) async throws -> GrandPrix? {
        try await singleGrandPrix(
            year: year, round: round, driverId: driverId, constructorId: constructorId,
            resource: "sprint"
        )
    }

    // MARK: - Shared helpers

    /// `pick` chooses the driver or constructor list of each standings table.
    private func standings(
        path: String,
        pick: (StandingsListDTO) -> [StandingDTO]?
    ) async throws -> [Standing] {
        let dtos = try await client.fetchAll(path: path) { page in
            page.data.standingsTable?.standingsLists.flatMap { pick($0) ?? [] } ?? []
        }
        return try dtos.enumerated().map { index, dto in
            try dto.toStanding(fallbackPosition: index + 1)
        }
    }

    private func grandPrixList(path: String) async throws -> [GrandPrix] {
        let dtos = try await client.fetchAll(path: path) { $0.data.raceTable?.races ?? [] }
        return try dtos.map { try $0.toGrandPrix() }
    }

    /// Joins neighbouring entries of the same race into one, keeping their results in order.
    private func mergingSplitRaces(_ grandPrixList: [GrandPrix]) -> [GrandPrix] {
        var merged: [GrandPrix] = []
        for grandPrix in grandPrixList {
            if var previous = merged.last,
               previous.season == grandPrix.season,
               previous.round == grandPrix.round {
                previous.raceResults = (previous.raceResults ?? []) + (grandPrix.raceResults ?? [])
                merged[merged.count - 1] = previous
            } else {
                merged.append(grandPrix)
            }
        }
        return merged
    }

    private func singleGrandPrix(
        year: Int?,
        round: Int,
        driverId: String?,
        constructorId: String?,
        resource: String
    ) async throws -> GrandPrix? {
        let path = JolpicaPath.build(
            year: year, round: round, driverId: driverId, constructorId: constructorId,
            resource: resource
        )
        return try await grandPrixList(path: path).first
    }

    private func seasonList(path: String) async throws -> [Season] {
        let dtos = try await client.fetchAll(path: path) { $0.data.seasonTable?.seasons ?? [] }
        return try dtos.map { try $0.toSeason() }
    }
}
