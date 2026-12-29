//
//  NotificationDelegate.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

import UserNotifications

// iOS runs app code only when a notification arrives in the foreground or is tapped
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    private let analytics: AnalyticsTracking
    private var tracked: Set<String> = []

    init(analytics: AnalyticsTracking) {
        self.analytics = analytics
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        track(notification)
        return [.banner, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        track(response.notification)
    }

    // a banner that was shown and then tapped counts once
    private func track(_ notification: UNNotification) {
        let key = "\(notification.request.identifier) \(notification.date.timeIntervalSince1970)"
        guard tracked.insert(key).inserted else { return }

        let content = notification.request.content
        analytics.track(.notificationTriggered(title: content.title, message: content.body))
    }
}
