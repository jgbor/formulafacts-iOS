//
//  ModelContainer+FormulaFacts.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import SwiftData

extension ModelContainer {
    static func formulaFacts(inMemory: Bool = false) throws -> ModelContainer {
        try ModelContainer(
            for: SeasonEntity.self, DriverEntity.self, ConstructorEntity.self, RaceEntity.self,
            RaceResultEntity.self, QualifyingResultEntity.self,
            DriverStandingEntity.self, ConstructorStandingEntity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory)
        )
    }
}
