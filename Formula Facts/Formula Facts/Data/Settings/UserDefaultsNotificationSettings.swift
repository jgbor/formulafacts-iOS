//
//  UserDefaultsNotificationSettings.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

import Foundation

final class UserDefaultsNotificationSettings: NotificationSettings {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var enabledTypes: Set<NotificationType> {
        Set(NotificationType.allCases.filter { type in
            defaults.bool(forKey: key(for: type))
        })
    }

    func setEnabled(_ enabled: Bool, for type: NotificationType) {
        defaults.set(enabled, forKey: key(for: type))
    }

    private func key(for type: NotificationType) -> String {
        "notification.\(type)"
    }
}
