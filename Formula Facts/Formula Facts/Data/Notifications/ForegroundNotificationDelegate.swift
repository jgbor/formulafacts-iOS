//
//  ForegroundNotificationDelegate.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

import UserNotifications

final class ForegroundNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
