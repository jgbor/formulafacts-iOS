//
//  Formula_FactsApp.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 16..
//

import SwiftUI
import SwiftData

@main
struct Formula_FactsApp: App {
    private let repository: FormulaOneRepository

    init() {
        do {
            let container = try ModelContainer.formulaFacts()
            repository = DefaultFormulaOneRepository(
                service: JolpicaService(),
                store: LocalStore(modelContainer: container)
            )
        } catch {
            fatalError("Could not create the database: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            HomeView(vm: HomeViewModel(repository: repository))
        }
    }
}
