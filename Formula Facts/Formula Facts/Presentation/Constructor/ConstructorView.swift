import SwiftUI

struct ConstructorView: View {
    @State private var vm: ConstructorViewModel

    init(vm: ConstructorViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 8) {
            ConstructorInfoCard(constructor: vm.state.constructor, firstSeason: vm.state.firstSeason)

            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(vm.state.seasons) { season in
                        seasonCard(season)
                            .task(id: vm.state.refreshCount) {
                                await vm.send(.loadStanding(year: season.year))
                            }
                    }
                }
            }
            .overlay {
                if vm.state.seasons.isEmpty {
                    if vm.state.isLoading {
                        ProgressView()
                    } else {
                        ContentUnavailableView("No data", systemImage: "flag.checkered")
                    }
                }
            }
        }
        .padding([.horizontal, .top])
        .task {
            await vm.send(.load)
        }
        .noConnectionBar {
            await vm.send(.refresh)
        }
        .f1NavigationBar()
        .toolbar {
            if let url = vm.state.constructor.url {
                Link(destination: url) {
                    Image(systemName: "arrow.up.forward.square")
                }
            }
        }
    }

    private func seasonCard(_ season: Season) -> some View {
        let year = season.year

        return ParticipantSeasonCard(
            year: year,
            standing: vm.state.standings[year],
            isLoading: vm.state.loadingStandings.contains(year),
            isExpanded: Binding(
                get: { vm.state.expandedYear == year },
                set: { _ in Task { await vm.send(.toggle(year: year)) } }
            )
        ) {
            let races = vm.state.racesWithResults(of: year)

            if !races.isEmpty {
                ForEach(races) { race in
                    NavigationLink(value: Route.grandPrix(race)) {
                        ConstructorRaceRow(grandPrix: race)
                    }
                    .buttonStyle(.plain)
                }
            } else if vm.state.loadingResults.contains(year) {
                ProgressView()
                    .padding()
            } else {
                Text("No data")
                    .padding()
            }
        }
    }
}
