//
//  GrandPrixMappingTests.swift
//  Formula FactsTests
//

import Foundation
import Testing
@testable import Formula_Facts

struct GrandPrixMappingTests {
    private static let bahrainJSON = #"""
    {
      "season": "2024",
      "round": "1",
      "raceName": "Bahrain Grand Prix",
      "date": "2024-03-02",
      "time": "15:00:00Z",
      "Qualifying": { "date": "2024-03-01", "time": "16:00:00Z" }
    }
    """#

    @MainActor
    @Test func combinesDateAndTimeIntoUtcInstants() throws {
        let dto = try JSONDecoder().decode(GrandPrixDTO.self, from: Data(Self.bahrainJSON.utf8))

        let grandPrix = try dto.toGrandPrix()

        #expect(grandPrix.season == 2024)
        #expect(grandPrix.round == 1)
        #expect(grandPrix.startTime == Date(timeIntervalSince1970: 1_709_391_600)) // 2024-03-02 15:00 UTC
        #expect(grandPrix.qualifyingTime == Date(timeIntervalSince1970: 1_709_308_800)) // 2024-03-01 16:00 UTC
        #expect(grandPrix.sprintTime == nil)
    }

    @MainActor
    @Test func dateWithoutTimeMeansMidnightUtc() {
        let date = ApiDate.parse(date: "2024-03-02", time: nil)

        #expect(date == Date(timeIntervalSince1970: 1_709_337_600)) // 2024-03-02 00:00 UTC
    }
}
