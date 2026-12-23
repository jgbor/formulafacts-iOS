//
//  RaceEntityTests.swift
//  Formula FactsTests
//

import Foundation
import SwiftData
import Testing
@testable import Formula_Facts

struct RaceEntityTests {
    private static func grandPrix(round: Int, circuit: Circuit?) -> GrandPrix {
        GrandPrix(
            season: 2024,
            round: round,
            name: "Bahrain Grand Prix",
            url: URL(string: "https://example.com/race"),
            circuit: circuit,
            startTime: Date(timeIntervalSince1970: 1_709_391_600),
            qualifyingTime: Date(timeIntervalSince1970: 1_709_308_800),
            sprintTime: nil,
            firstPracticeTime: Date(timeIntervalSince1970: 1_709_222_400),
            secondPracticeTime: nil,
            thirdPracticeTime: nil,
            sprintQualifyingTime: nil,
            sprintShootoutTime: nil
        )
    }

    @MainActor
    @Test func roundTripsWithAndWithoutCircuit() throws {
        let container = try ModelContainer(
            for: RaceEntity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let circuit = Circuit(
            id: "bahrain",
            name: "Bahrain International Circuit",
            url: URL(string: "https://example.com/circuit"),
            country: "Bahrain",
            city: "Sakhir"
        )
        let withCircuit = Self.grandPrix(round: 1, circuit: circuit)
        let withoutCircuit = Self.grandPrix(round: 2, circuit: nil)

        context.insert(RaceEntity(withCircuit))
        context.insert(RaceEntity(withoutCircuit))
        try context.save()

        let stored = try context
            .fetch(FetchDescriptor<RaceEntity>(sortBy: [SortDescriptor(\.round)]))
            .map { $0.toGrandPrix() }
        #expect(stored == [withCircuit, withoutCircuit])
    }
}
