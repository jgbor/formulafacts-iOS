//
//  SeasonView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import SwiftUI

enum SeasonTab {
    case races, standings
}

struct SeasonView: View {
    @State private var vm: SeasonViewModel
    @State private var tab: SeasonTab

    init(vm: SeasonViewModel, initialTab: SeasonTab = .races) {
        _vm = State(initialValue: vm)
        _tab = State(initialValue: initialTab)
    }

    var body: some View {
        Group {
            switch tab {
            case .races:
                races
            case .standings:
                StandingsPager(
                    driverStandings: vm.state.driverStandings,
                    constructorStandings: vm.state.constructorStandings,
                    isLoading: vm.state.isLoading
                )
                .padding(.top)
            }
        }
        .overlay {
            if tab == .races && vm.state.races.isEmpty {
                if vm.state.isLoading {
                    ProgressView()
                } else {
                    ContentUnavailableView("No data", systemImage: "flag.checkered")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Picker("Page", selection: $tab) {
                Text("Races").tag(SeasonTab.races)
                Text("Standings").tag(SeasonTab.standings)
            }
            .pickerStyle(.segmented)
            .padding()
            .background(Color.screenBackground)
        }
        .task {
            await vm.send(.load)
        }
        .noConnectionBar {
            await vm.send(.load)
        }
        .f1NavigationBar(String(vm.state.year))
        .toolbar {
            if let url = vm.state.season?.url {
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: url) {
                        Image(systemName: "arrow.up.forward.square")
                    }
                }
            }
        }
    }

    private var races: some View {
        List(vm.state.racesWithResults) { race in
            NavigationLink(value: Route.grandPrix(race)) {
                SeasonRaceRow(grandPrix: race)
            }
            .navigationLinkIndicatorVisibility(.hidden)
            .listRowBackground(Color.f1Red)
        }
        .listRowSpacing(8)
        .scrollContentBackground(.hidden)
    }
}
