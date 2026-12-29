//
//  NotificationSettings.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

protocol NotificationSettings {
    var enabledTypes: Set<NotificationType> { get }
    func setEnabled(_ enabled: Bool, for type: NotificationType)
}
