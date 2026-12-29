//
//  SeasonViewModel.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import Foundation
import Observation

@Observable
final class SeasonViewModel {
    struct State {
        let year: Int
        var isLoading = false
        var season: Season?
        var races: [GrandPrix] = []
        var raceResults: [GrandPrix] = []
        var driverStandings: [Standing] = []
        var constructorStandings: [Standing] = []

        var racesWithResults: [GrandPrix] {
            races.map { race in
                var race = race
                race.raceResults = raceResults.first { $0.round == race.round }?.raceResults
                return race
            }
        }
    }

    enum Action {
        case load
    }

    private(set) var state: State

    private let repository: FormulaOneRepository
    private let analytics: AnalyticsTracking
    private var hasTrackedView = false

    init(year: Int, repository: FormulaOneRepository, analytics: AnalyticsTracking) {
        self.state = State(year: year)
        self.repository = repository
        self.analytics = analytics
    }

    func send(_ action: Action) async {
        switch action {
        case .load:
            trackView()
            await load()
        }
    }

    // once per screen: load also runs again on reconnect and on coming back
    private func trackView() {
        guard !hasTrackedView else { return }
        hasTrackedView = true
        analytics.track(.screenViewed(.season, id: String(state.year), name: String(state.year)))
    }

    private func load() async {
        state.isLoading = true

        async let season: Void = loadSeason()
        async let races: Void = loadRaces()
        async let results: Void = loadRaceResults()
        async let drivers: Void = loadDriverStandings()
        async let constructors: Void = loadConstructorStandings()
        _ = await (season, races, results, drivers, constructors)

        state.isLoading = false
    }

    private func loadSeason() async {
        await collect(repository.allSeasons()) { seasons in
            state.season = seasons.first { $0.year == state.year }
        }
    }

    private func loadRaces() async {
        await collect(repository.racesOfSeason(year: state.year)) { state.races = $0 }
    }

    private func loadRaceResults() async {
        let results = repository.raceResultsOfSeason(year: state.year, driverId: nil, constructorId: nil)
        await collect(results) { state.raceResults = $0 }
    }

    private func loadDriverStandings() async {
        await collect(repository.driverStandings(year: state.year)) { state.driverStandings = $0 }
    }

    private func loadConstructorStandings() async {
        await collect(repository.constructorStandings(year: state.year)) { state.constructorStandings = $0 }
    }

    private func collect<Value>(_ stream: DataStream<Value>, update: (Value) -> Void) async {
        do {
            for try await value in stream {
                update(value)
            }
        } catch {}
    }
}
