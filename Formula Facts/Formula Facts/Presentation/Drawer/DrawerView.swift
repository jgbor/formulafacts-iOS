//
//  DrawerView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import SwiftUI

struct DrawerView: View {
    @State private var vm: DrawerViewModel
    @State private var expandedYear: Int?
    private let onSelect: (Route) -> Void

    init(vm: DrawerViewModel, onSelect: @escaping (Route) -> Void) {
        _vm = State(initialValue: vm)
        self.onSelect = onSelect
    }

    var body: some View {
        VStack(spacing: 0) {
            section("Seasons", isEmpty: vm.state.seasons.isEmpty) {
                ForEach(vm.state.seasons) { season in
                    seasonRow(season.year)
                }
            }
            Divider()
            section("Current teams", isEmpty: vm.state.teams.isEmpty) {
                ForEach(vm.state.teams) { team in
                    row(team.name, route: .constructor(team))
                }
            }
            Divider()
            section("Current drivers", isEmpty: vm.state.drivers.isEmpty) {
                ForEach(vm.state.drivers) { driver in
                    row(driver.fullName, route: .driver(driver))
                }
            }
        }
        .padding(.top)
        .background(Color.screenBackground)
        .task {
            await vm.send(.load)
        }
    }

    private func section<Rows: View>(
        _ title: LocalizedStringResource,
        isEmpty: Bool,
        @ViewBuilder rows: () -> Rows
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .padding([.horizontal, .top])

            List {
                rows()
                    .listRowBackground(Color.clear)
                    .listRowSeparatorTint(Color.f1Red)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .overlay {
                if isEmpty {
                    if vm.state.isLoading {
                        ProgressView()
                    } else {
                        Text("No data found at this time")
                    }
                }
            }
        }
    }

    private func seasonRow(_ year: Int) -> some View {
        DisclosureGroup(
            String(year),
            isExpanded: Binding(
                get: { expandedYear == year },
                set: { expandedYear = $0 ? year : nil }
            )
        ) {
            row(String(localized: "Races"), route: .season(year: year, tab: .races))
            row(String(localized: "Standings"), route: .season(year: year, tab: .standings))
        }
        .tint(.primary)
    }

    private func row(_ title: String, route: Route) -> some View {
        Button {
            onSelect(route)
        } label: {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
            }
        }
        .foregroundStyle(.primary)
    }
}
