//
//  LocalStoreTests.swift
//  Formula FactsTests
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData
import Testing
@testable import Formula_Facts

struct LocalStoreTests {
    private func driver(_ id: String) -> Driver {
        Driver(id: id, permanentNumber: nil, code: nil, url: nil,
               givenName: "G", familyName: id, dateOfBirth: nil, nationality: nil)
    }

    @MainActor
    @Test func refreshReplacesTheDriversOfOneSeasonOnly() async throws {
        let store = LocalStore(modelContainer: try .formulaFacts(inMemory: true))

        try await store.save(drivers: [driver("a"), driver("b")], year: 2024)
        try await store.save(drivers: [driver("a")], year: 2023)
        try await store.save(drivers: [driver("b")], year: 2024)

        let drivers2024 = try await store.driversOfSeason(year: 2024).map(\.id)
        let drivers2023 = try await store.driversOfSeason(year: 2023).map(\.id)
        #expect(drivers2024 == ["b"])
        #expect(drivers2023 == ["a"])
    }
}
