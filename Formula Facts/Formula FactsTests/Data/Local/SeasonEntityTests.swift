//
//  SeasonEntityTests.swift
//  Formula FactsTests
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData
import Testing
@testable import Formula_Facts

struct SeasonEntityTests {
    @MainActor
    @Test func insertingTheSameYearAgainUpdatesTheRow() throws {
        let container = try ModelContainer(
            for: SeasonEntity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext

        context.insert(SeasonEntity(Season(year: 2024, url: nil)))
        try context.save()
        context.insert(SeasonEntity(Season(year: 2024, url: URL(string: "https://example.com"))))
        try context.save()

        let seasons = try context.fetch(FetchDescriptor<SeasonEntity>()).map { $0.toSeason() }
        #expect(seasons.count == 1)
        #expect(seasons.first?.url == URL(string: "https://example.com"))
    }
}
