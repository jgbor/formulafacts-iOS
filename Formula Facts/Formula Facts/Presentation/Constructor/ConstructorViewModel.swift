import Foundation
import Observation

@Observable
final class ConstructorViewModel {
    struct State {
        let constructor: Constructor
        var isLoading = false
        var refreshCount = 0
        var seasons: [Season] = []
        var standings: [Int: Standing] = [:]
        var loadingStandings: Set<Int> = []
        var expandedYear: Int?
        var races: [Int: [GrandPrix]] = [:]
        var raceResults: [Int: [GrandPrix]] = [:]
        var loadingResults: Set<Int> = []

        // seasons are sorted newest first
        var firstSeason: Int? {
            seasons.last?.year
        }

        func racesWithResults(of year: Int) -> [GrandPrix] {
            (races[year] ?? []).map { race in
                var race = race
                race.raceResults = raceResults[year]?.first { $0.round == race.round }?.raceResults
                return race
            }
        }
    }

    enum Action {
        case load
        case refresh
        case loadStanding(year: Int)
        case toggle(year: Int)
    }

    private(set) var state: State

    private let repository: FormulaOneRepository
    private let analytics: AnalyticsTracking
    private var hasTrackedView = false

    init(constructor: Constructor, repository: FormulaOneRepository, analytics: AnalyticsTracking) {
        self.state = State(constructor: constructor)
        self.repository = repository
        self.analytics = analytics
    }

    func send(_ action: Action) async {
        switch action {
        case .load:
            trackView()
            await loadSeasons()
        case .refresh:
            await loadSeasons()
            state.refreshCount += 1     // restarts the cards' tasks, so missing standings load
        case .loadStanding(let year):
            await loadStanding(year: year)
        case .toggle(let year):
            await toggle(year: year)
        }
    }

    // once per screen: load also runs again on reconnect and on coming back
    private func trackView() {
        guard !hasTrackedView else { return }
        hasTrackedView = true
        analytics.track(.screenViewed(.constructor, id: state.constructor.id, name: state.constructor.name))
    }

    private func loadSeasons() async {
        state.isLoading = true
        await collect(repository.seasonsOfConstructor(state.constructor)) { seasons in
            state.seasons = seasons.sorted { $0.year > $1.year }
        }
        state.isLoading = false
    }

    private func loadStanding(year: Int) async {
        guard state.standings[year] == nil, !state.loadingStandings.contains(year) else { return }

        state.loadingStandings.insert(year)
        await collect(repository.constructorStandings(year: year)) { standings in
            state.standings[year] = standings.first { $0.constructor?.id == state.constructor.id }
        }
        state.loadingStandings.remove(year)
    }

    private func toggle(year: Int) async {
        guard state.expandedYear != year else {
            state.expandedYear = nil
            return
        }
        state.expandedYear = year

        state.loadingResults.insert(year)
        async let races: Void = loadRaces(year: year)
        async let results: Void = loadRaceResults(year: year)
        _ = await (races, results)
        state.loadingResults.remove(year)
    }

    private func loadRaces(year: Int) async {
        await collect(repository.racesOfSeason(year: year)) { state.races[year] = $0 }
    }

    private func loadRaceResults(year: Int) async {
        let results = repository.raceResultsOfSeason(year: year, driverId: nil, constructorId: state.constructor.id)
        await collect(results) { state.raceResults[year] = $0 }
    }

    private func collect<Value>(_ stream: DataStream<Value>, update: (Value) -> Void) async {
        do {
            for try await value in stream {
                update(value)
            }
        } catch {}
    }
}
