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
    @State private var vm: HomeViewModel
    @State private var tab = StandingsTab.drivers
    @Environment(\.colorScheme) private var colorScheme

    init(vm: HomeViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 12) {
            cards
                .padding([.horizontal, .top])
            
            seasonButton

            Picker("Standings", selection: $tab) {
                Text("Drivers").tag(StandingsTab.drivers)
                Text("Constructors").tag(StandingsTab.constructors)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            standingsPager
        }
        .overlay {
            if vm.state.isLoading && vm.state.driverStandings.isEmpty {
                ProgressView()
            }
        }
        .task {
            await vm.send(.load)
        }
        .f1NavigationBar()
    }

    private var cards: some View {
        VStack(spacing: 8) {
            if let next = vm.state.nextGrandPrix {
                NavigationLink(value: Route.grandPrix(next)) {
                    nextCard
                }
                .buttonStyle(.plain)
            } else {
                nextCard
            }

            if let previous = vm.state.previousGrandPrix {
                NavigationLink(value: Route.grandPrix(previous)) {
                    previousCard
                }
                .buttonStyle(.plain)
            } else {
                previousCard
            }
        }
    }

    private var previousCard: some View {
        GrandPrixCard(title: "Previous Grand Prix", grandPrix: vm.state.previousGrandPrix)
            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.primary))
            
    }
    
    private var nextCard: some View {
        GrandPrixCard(title: "Next Grand Prix", grandPrix: vm.state.nextGrandPrix, showsDate: true)
            .foregroundStyle(Color.onF1Red)
            .background(Color.f1Red, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.black))
    }
    
    @ViewBuilder
    private var seasonButton: some View {
        if let year = (vm.state.nextGrandPrix ?? vm.state.previousGrandPrix)?.season {
            NavigationLink("Current Season", value: Route.season(year: year))
                .buttonStyle(.borderedProminent)
                .tint(colorScheme == .dark ? Color(.systemGray4) : .black)
        }
    }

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
            .contentMargins(.top, 8, for: .scrollContent)
            .tag(StandingsTab.drivers)

            List(vm.state.constructorStandings) { standing in
                StandingRow(standing: standing, title: standing.constructor?.name ?? "")
            }
            .listStyle(.plain)
            .contentMargins(.top, 8, for: .scrollContent)
            .tag(StandingsTab.constructors)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea(edges: .bottom)
    }
}
