//
//  NotificationScheduler.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

protocol NotificationScheduler {
    func requestPermission() async -> Bool
    func replaceAll(with notifications: [PlannedNotification]) async
}
