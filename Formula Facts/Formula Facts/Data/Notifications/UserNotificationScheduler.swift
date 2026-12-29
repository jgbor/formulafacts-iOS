//
//  UserNotificationScheduler.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

import Foundation
import UserNotifications

final class UserNotificationScheduler: NotificationScheduler {
    private let center = UNUserNotificationCenter.current()

    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func replaceAll(with notifications: [PlannedNotification]) async {
        center.removeAllPendingNotificationRequests()
        for plan in notifications {
            let notificationContent = UNMutableNotificationContent()
            notificationContent.title = plan.title
            notificationContent.body = plan.body
            notificationContent.sound = .default
            
            let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: plan.fireDate)
            let notificationTrigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            
            let notificationRequest = UNNotificationRequest(identifier: plan.id, content: notificationContent, trigger: notificationTrigger)
            
            try? await center.add(notificationRequest)
        }
    }
}
