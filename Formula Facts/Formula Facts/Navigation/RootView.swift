//
//  RootView.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

struct RootView: View {
    let repository: FormulaOneRepository
    let notifications: NotificationUpdater
    @State private var path: [Route] = []
    @State private var showsDrawer = false
    
    var body: some View {
        NavigationStack(path: $path) {
            HomeView(vm: HomeViewModel(repository: repository, notifications: notifications))
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Menu", systemImage: "line.3.horizontal") {
                            showsDrawer = true
                        }
                    }
                }
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
        .sheet(isPresented: $showsDrawer) {
            DrawerView(vm: DrawerViewModel(repository: repository)) { route in
                showsDrawer = false
                path.append(route)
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
            
        case .season(let year, let tab):
            SeasonView(vm: SeasonViewModel(year: year, repository: repository), initialTab: tab)
        }
    }
}
