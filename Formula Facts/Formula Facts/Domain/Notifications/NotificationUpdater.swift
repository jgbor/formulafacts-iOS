//
//  NotificationUpdater.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 29..
//

import Foundation

final class NotificationUpdater {
    private let repository: FormulaOneRepository
    private let settings: NotificationSettings
    private let scheduler: NotificationScheduler

    init(repository: FormulaOneRepository, settings: NotificationSettings, scheduler: NotificationScheduler) {
        self.repository = repository
        self.settings = settings
        self.scheduler = scheduler
    }

    var enabledTypes: Set<NotificationType> {
        settings.enabledTypes
    }

    func setEnabled(_ enabled: Bool, for type: NotificationType) async {
        if enabled {
            guard await scheduler.requestPermission() else { return }
        }
        settings.setEnabled(enabled, for: type)
        await reschedule()
    }

    func reschedule() async {
        guard !enabledTypes.isEmpty else {
            await scheduler.replaceAll(with: [])
            return
        }

        var races: [GrandPrix] = []
        do {
            for try await value in repository.racesOfSeason() {
                races = value
            }
        } catch {}
        // nothing loaded: keep what is already scheduled
        guard !races.isEmpty else { return }

        await scheduler.replaceAll(with: NotificationPlanner.plan(races: races, enabled: enabledTypes, now: .now))
    }
}
