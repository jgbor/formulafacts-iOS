//
//  HomeView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

enum StandingsTab {
    case drivers, constructors
}

struct HomeView: View {
    @State private var vm: HomeViewModel   // survives redraws
    @State private var tab = StandingsTab.drivers

    init(vm: HomeViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        // The cards and the picker stay in place; only the standings scroll
        VStack(spacing: 12) {
            cards
                .padding(.horizontal)

            Picker("Standings", selection: $tab) {
                Text("Drivers").tag(StandingsTab.drivers)
                Text("Constructors").tag(StandingsTab.constructors)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            standingsPager
        }
        .overlay {
            // only when there is nothing to show yet
            if vm.state.isLoading && vm.state.driverStandings.isEmpty {
                ProgressView()
            }
        }
        .task {
            await vm.send(.load)
        }
    }

    private var cards: some View {
        VStack(spacing: 8) {
            GrandPrixCard(title: "Next Grand Prix", grandPrix: vm.state.nextGrandPrix, showsDate: true)
                .foregroundStyle(Color.onF1Red)
                .background(Color.f1Red, in: RoundedRectangle(cornerRadius: 16))

            GrandPrixCard(title: "Previous Grand Prix", grandPrix: vm.state.previousGrandPrix)
                .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    // Swiping changes `tab`, so the picker follows, and the other way round
    private var standingsPager: some View {
        TabView(selection: $tab) {
            List(vm.state.driverStandings) { standing in
                StandingRow(
                    standing: standing,
                    title: standing.driver?.fullName ?? "",
                    subtitle: standing.constructors?.map(\.name).joined(separator: ", ")
                )
            }
            .listStyle(.plain)
            .contentMargins(.top, 8, for: .scrollContent)   // keeps the first row clear of the edge
            .tag(StandingsTab.drivers)

            List(vm.state.constructorStandings) { standing in
                StandingRow(standing: standing, title: standing.constructor?.name ?? "")
            }
            .listStyle(.plain)
            .contentMargins(.top, 8, for: .scrollContent)   // keeps the first row clear of the edge
            .tag(StandingsTab.constructors)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea(edges: .bottom)
    }
}

#if DEBUG
#Preview {
    HomeView(vm: HomeViewModel(repository: FakeFormulaOneRepository()))
}
#endif
