//
//  RootView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

struct RootView: View {
    let repository: FormulaOneRepository
    
    var body: some View {
        NavigationStack {
            HomeView(vm: HomeViewModel(repository: repository))
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .grandPrix(let grandPrix):
            GrandPrixView(vm: GrandPrixViewModel(grandPrix: grandPrix, repository: repository))
        case .driver(let driver):
            DriverView(vm: DriverViewModel(driver: driver, repository: repository))
        case .constructor(let constructor):
            ConstructorView(vm: ConstructorViewModel(constructor: constructor, repository: repository))
        case .season(let year):
            SeasonView(vm: SeasonViewModel(year: year, repository: repository))
        }
    }
}
