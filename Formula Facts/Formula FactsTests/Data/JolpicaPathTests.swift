//
//  JolpicaPathTests.swift
//  Formula FactsTests
//

import Testing
@testable import Formula_Facts

struct JolpicaPathTests {
    @MainActor
    @Test func buildsPathsLikeTheAndroidEndpoints() {
        #expect(JolpicaPath.build(year: 2024, resource: "driverstandings") == "2024/driverstandings/")
        #expect(JolpicaPath.build(year: nil, resource: "races") == "current/races/")
        #expect(JolpicaPath.build(year: 2024, round: 5, resource: "results") == "2024/5/results/")
        #expect(
            JolpicaPath.build(year: 2024, round: 5, driverId: "max_verstappen", resource: "qualifying")
            == "2024/5/drivers/max_verstappen/qualifying/"
        )
        #expect(
            JolpicaPath.build(year: 2024, constructorId: "ferrari", resource: "results")
            == "2024/constructors/ferrari/results/"
        )
        // Like Android, the driver wins when both filters are given.
        #expect(
            JolpicaPath.build(year: 2024, driverId: "alonso", constructorId: "ferrari", resource: "results")
            == "2024/drivers/alonso/results/"
        )
    }
}
