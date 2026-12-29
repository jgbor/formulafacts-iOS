//
//  HomeView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

struct HomeView: View {
    @State private var vm: HomeViewModel

    init(vm: HomeViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 12) {
            cards
                .padding([.horizontal, .top])
            
            seasonButton

            StandingsPager(
                driverStandings: vm.state.driverStandings,
                constructorStandings: vm.state.constructorStandings,
                isLoading: vm.state.isLoading
            )
        }
        .task {
            await vm.send(.load)
        }
        .noConnectionBar {
            await vm.send(.load)
        }
        .f1NavigationBar()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                notificationMenu
            }
        }
    }

    private var notificationMenu: some View {
        Menu("Notifications", systemImage: "bell.fill") {
            Toggle("Races", isOn: notificationBinding(.race))
            Toggle("Qualifying", isOn: notificationBinding(.qualifying))
            Toggle("Practice", isOn: notificationBinding(.practice))
        }
        .menuActionDismissBehavior(.disabled)
    }

    private func notificationBinding(_ type: NotificationType) -> Binding<Bool> {
        Binding(
            get: { vm.state.enabledNotifications.contains(type) },
            set: { enabled in Task { await vm.send(.setNotification(type, enabled: enabled)) } }
        )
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
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.black))
            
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
                .tint(.black)
        }
    }
}
