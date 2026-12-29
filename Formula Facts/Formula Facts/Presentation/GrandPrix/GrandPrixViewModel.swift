//
//  GrandPrixViewModel.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import Foundation
import Observation

@Observable
final class GrandPrixViewModel {
    struct State {
        var grandPrix: GrandPrix
        var isLoading = false
    }

    enum Action {
        case load
    }

    private(set) var state: State

    private let repository: FormulaOneRepository
    private let analytics: AnalyticsTracking
    private var hasTrackedView = false

    init(grandPrix: GrandPrix, repository: FormulaOneRepository, analytics: AnalyticsTracking) {
        self.state = State(grandPrix: grandPrix)
        self.repository = repository
        self.analytics = analytics
    }

    func send(_ action: Action) async {
        switch action {
        case .load:
            trackView()
            await loadResults()
        }
    }

    // once per screen: load also runs again on reconnect and on coming back
    private func trackView() {
        guard !hasTrackedView else { return }
        hasTrackedView = true
        analytics.track(.screenViewed(.grandPrix, id: state.grandPrix.name, name: state.grandPrix.name))
    }

    private func loadResults() async {
        state.isLoading = true

        let results = repository.resultsOfGrandPrix(
            year: state.grandPrix.season,
            round: state.grandPrix.round
        )
        do {
            for try await grandPrix in results {
                guard let grandPrix else { continue }

                // only the results, so the session times stay
                state.grandPrix.raceResults = grandPrix.raceResults
                state.grandPrix.qualifyingResults = grandPrix.qualifyingResults
                state.grandPrix.sprintResults = grandPrix.sprintResults
            }
        } catch {}

        state.isLoading = false
    }
}
