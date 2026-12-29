//
//  HomeStore.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import Foundation
import Observation

@Observable
final class HomeViewModel {
    struct State {
        var isLoading = false
        var nextGrandPrix: GrandPrix?
        var previousGrandPrix: GrandPrix?
        var driverStandings: [Standing] = []
        var constructorStandings: [Standing] = []
        var enabledNotifications: Set<NotificationType> = []
    }

    enum Action {
        case load
        case setNotification(NotificationType, enabled: Bool)
    }

    private(set) var state = State()      // anyone reads, only the store writes

    private let repository: FormulaOneRepository

    private let notifications: NotificationUpdater

    private let analytics: AnalyticsTracking

    init(repository: FormulaOneRepository, notifications: NotificationUpdater, analytics: AnalyticsTracking) {
        self.repository = repository
        self.notifications = notifications
        self.analytics = analytics
    }

    func send(_ action: Action) async {
        switch action {
        case .load:
            await load()
        case .setNotification(let type, let enabled):
            await notifications.setEnabled(enabled, for: type)
            state.enabledNotifications = notifications.enabledTypes
            // not enabled if the permission was denied
            if enabled, state.enabledNotifications.contains(type) {
                analytics.track(.notificationsEnabled(type))
            }
        }
    }

    private func load() async {
        state.isLoading = true
        state.enabledNotifications = notifications.enabledTypes

        // all four run at the same time
        async let next: Void = loadNextGrandPrix()
        async let previous: Void = loadPreviousGrandPrix()
        async let drivers: Void = loadDriverStandings()
        async let constructors: Void = loadConstructorStandings()
        _ = await (next, previous, drivers, constructors)

        state.isLoading = false

        await notifications.reschedule()
    }

    private func loadNextGrandPrix() async {
        await collect(repository.nextGrandPrix()) { state.nextGrandPrix = $0 }
    }

    private func loadPreviousGrandPrix() async {
        await collect(repository.previousGrandPrix()) { state.previousGrandPrix = $0 }
    }

    private func loadDriverStandings() async {
        await collect(repository.driverStandings()) { state.driverStandings = $0 }
    }

    private func loadConstructorStandings() async {
        await collect(repository.constructorStandings()) { state.constructorStandings = $0 }
    }

    private func collect<Value>(_ stream: DataStream<Value>, update: (Value) -> Void) async {
        do {
            for try await value in stream {
                update(value)
            }
        } catch {}
    }
}
