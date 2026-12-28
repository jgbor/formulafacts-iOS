//
//  SeasonView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import SwiftUI

struct SeasonView: View {
    @State private var vm: SeasonViewModel

    init(vm: SeasonViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        List(vm.state.racesWithResults) { race in
            NavigationLink(value: Route.grandPrix(race)) {
                SeasonRaceRow(grandPrix: race)
            }
            .navigationLinkIndicatorVisibility(.hidden)
            .listRowBackground(Color.f1Red)
        }
        .listRowSpacing(8)
        .scrollContentBackground(.hidden)
        .overlay {
            if vm.state.races.isEmpty {
                if vm.state.isLoading {
                    ProgressView()
                } else {
                    ContentUnavailableView("No data", systemImage: "flag.checkered")
                }
            }
        }
        .task {
            await vm.send(.load)
        }
        .f1NavigationBar(String(vm.state.year))
        .toolbar {
            if let url = vm.state.season?.url {
                Link(destination: url) {
                    Image(systemName: "arrow.up.forward.square")
                }
            }
        }
    }
}
