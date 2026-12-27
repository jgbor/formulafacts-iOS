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
                .navigationDestination(for: GrandPrix.self) { grandPrix in
                    GrandPrixView(vm: GrandPrixViewModel(grandPrix: grandPrix, repository: repository))
                }
        }
    }
}
