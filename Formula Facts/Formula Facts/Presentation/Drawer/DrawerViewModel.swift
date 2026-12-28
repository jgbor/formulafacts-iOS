//
//  DrawerViewModel.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import Foundation
import Observation

@Observable
final class DrawerViewModel {
    struct State {
        var isLoading = false
        var seasons: [Season] = []
        var teams: [Constructor] = []
        var drivers: [Driver] = []
    }

    enum Action {
        case load
    }

    private(set) var state = State()

    private let repository: FormulaOneRepository

    init(repository: FormulaOneRepository) {
        self.repository = repository
    }

    func send(_ action: Action) async {
        switch action {
        case .load:
            await load()
        }
    }

    private func load() async {
        state.isLoading = true

        async let seasons: Void = loadSeasons()
        async let teams: Void = loadTeams()
        async let drivers: Void = loadDrivers()
        _ = await (seasons, teams, drivers)

        state.isLoading = false
    }

    private func loadSeasons() async {
        await collect(repository.allSeasons()) { seasons in
            state.seasons = seasons.sorted { $0.year > $1.year }
        }
    }

    private func loadTeams() async {
        await collect(repository.constructorsOfSeason()) { state.teams = $0 }
    }

    private func loadDrivers() async {
        await collect(repository.driversOfSeason()) { state.drivers = $0 }
    }

    private func collect<Value>(_ stream: DataStream<Value>, update: (Value) -> Void) async {
        do {
            for try await value in stream {
                update(value)
            }
        } catch {}
    }
}
