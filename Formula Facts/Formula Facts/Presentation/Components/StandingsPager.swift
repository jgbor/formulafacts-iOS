import SwiftUI

enum StandingsTab {
    case drivers, constructors
}

struct StandingsPager: View {
    let driverStandings: [Standing]
    let constructorStandings: [Standing]
    let isLoading: Bool

    @State private var tab = StandingsTab.drivers

    var body: some View {
        VStack(spacing: 12) {
            Picker("Standings", selection: $tab) {
                Text("Drivers").tag(StandingsTab.drivers)
                Text("Constructors").tag(StandingsTab.constructors)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            TabView(selection: $tab) {
                List(driverStandings) { standing in
                    if let driver = standing.driver {
                        NavigationLink(value: Route.driver(driver)) {
                            StandingRow(
                                standing: standing,
                                title: driver.fullName,
                                subtitle: standing.constructors?.map(\.name).joined(separator: ", ")
                            )
                        }
                        .navigationLinkIndicatorVisibility(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .contentMargins(.top, 8, for: .scrollContent)
                .overlay { emptyState(driverStandings) }
                .tag(StandingsTab.drivers)

                List(constructorStandings) { standing in
                    if let constructor = standing.constructor {
                        NavigationLink(value: Route.constructor(constructor)) {
                            StandingRow(standing: standing, title: constructor.name)
                        }
                        .navigationLinkIndicatorVisibility(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .contentMargins(.top, 8, for: .scrollContent)
                .overlay { emptyState(constructorStandings) }
                .tag(StandingsTab.constructors)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .bottom)
        }
    }

    @ViewBuilder
    private func emptyState(_ standings: [Standing]) -> some View {
        if standings.isEmpty {
            if isLoading {
                ProgressView()
            } else {
                Text("No data found at this time")
            }
        }
    }
}
