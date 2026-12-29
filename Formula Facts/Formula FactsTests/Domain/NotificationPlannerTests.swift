//
//  NotificationPlannerTests.swift
//  Formula FactsTests
//

import Foundation
import Testing
@testable import Formula_Facts

struct NotificationPlannerTests {

    @Test func plansOnlyEnabledFutureSessionsInTimeOrder() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let hour: TimeInterval = 3600
        let race = GrandPrix(
            season: 2027,
            round: 1,
            name: "Chinese Grand Prix",
            url: nil,
            circuit: nil,
            startTime: now + 48 * hour,
            qualifyingTime: now + 24 * hour,
            sprintTime: now + 20 * hour,
            firstPracticeTime: now + 2 * hour,          // practice is switched off
            secondPracticeTime: nil,
            thirdPracticeTime: nil,
            sprintQualifyingTime: now - hour,           // already over
            sprintShootoutTime: nil
        )

        let planned = NotificationPlanner.plan(races: [race], enabled: [.race, .qualifying], now: now)

        #expect(planned.map(\.id) == ["2027-1-Sprint race", "2027-1-Qualifying", "2027-1-Race"])
        #expect(planned.first?.body == "Sprint race starts in 10 minutes")
        #expect(planned.first?.fireDate == now + 20 * hour - 600)
    }
}
