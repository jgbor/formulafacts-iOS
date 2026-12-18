//
//  FakeFormulaOneRepositoryTest.swift
//  Formula FactsTests
//
//  Created by Jeges Gábor on 2026. 12. 18..
//

import Foundation
import Testing
@testable import Formula_Facts


struct FakeFormulaOneRepositoryTest {
    
    @MainActor
    @Test func driverStandingsEmitsStaleThenUpdatedTable() async throws {
        let repository = FakeFormulaOneRepository()
        repository.delay = .zero
        
        var standings: [[Standing]] = []
        
        for try await table in repository.driverStandings() {
            standings.append(table)
        }
        
        try #require(standings.count == 2)
        #expect(standings[0][0].points < standings[1][0].points)
    }
}
