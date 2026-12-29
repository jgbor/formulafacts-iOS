//
//  NotificationPlanner.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

import Foundation

nonisolated enum NotificationType: CaseIterable {
    case race, qualifying, practice
}

nonisolated struct PlannedNotification: Equatable {
    let id: String
    let title: String
    let body: String
    let fireDate: Date
}

nonisolated enum NotificationPlanner {
    static func plan(races: [GrandPrix], enabled: Set<NotificationType>, now: Date) -> [PlannedNotification] {
        var notifications: [PlannedNotification] = []
        
        for race in races {
            for type in NotificationType.allCases {
                if enabled.contains(type) {
                    let warningTime = 600   // seconds

                    let sessions: [(name: String, start: Date?)] = switch type {
                    case .practice: [
                        ("FP1", race.firstPracticeTime),
                        ("FP2", race.secondPracticeTime),
                        ("FP3", race.thirdPracticeTime),
                    ]
                    case .qualifying: [
                        ("Qualifying", race.qualifyingTime),
                        ("Sprint qualifying", race.sprintQualifyingTime),
                    ]
                    case .race: [
                        ("Race", race.startTime),
                        ("Sprint race", race.sprintTime),
                    ]
                    }

                    for session in sessions {
                        guard let startTime = session.start else { continue }
                        let fireDate = startTime.addingTimeInterval(TimeInterval(-warningTime))
                        guard fireDate > now else { continue }

                        let plannedNoti = PlannedNotification(
                            id: "\(race.id)-\(session.name)",
                            title: race.name,
                            body: "\(session.name) starts in \(warningTime / 60) minutes",
                            fireDate: fireDate
                        )
                        notifications.append(plannedNoti)
                    }
                }
            }
        }

        // iOS keeps at most 64 pending notifications, so keep the soonest ones
        return Array(notifications.sorted { $0.fireDate < $1.fireDate }.prefix(64))
    }
}
