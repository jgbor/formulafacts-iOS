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
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            
        }
        .modelContainer(sharedModelContainer)
    }
}
