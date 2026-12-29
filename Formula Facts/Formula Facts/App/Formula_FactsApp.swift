//
//  Formula_FactsApp.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 16..
//

import SwiftUI
import SwiftData
import UserNotifications
import FirebaseCore

@main
struct Formula_FactsApp: App {
    private let repository: FormulaOneRepository
    private let notifications: NotificationUpdater
    private let analytics: AnalyticsTracking = FirebaseAnalyticsTracker()
    private let notificationDelegate: NotificationDelegate

    init() {
        FirebaseApp.configure()

        let segments = UISegmentedControl.appearance()
        segments.selectedSegmentTintColor = UIColor(resource: .f1Red)
        segments.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        
        do {
            let container = try ModelContainer.formulaFacts()
            repository = DefaultFormulaOneRepository(
                service: JolpicaService(),
                store: LocalStore(modelContainer: container)
            )
        } catch {
            fatalError("Could not create the database: \(error)")
        }

        notifications = NotificationUpdater(
            repository: repository,
            settings: UserDefaultsNotificationSettings(),
            scheduler: UserNotificationScheduler()
        )
        notificationDelegate = NotificationDelegate(analytics: analytics)
        UNUserNotificationCenter.current().delegate = notificationDelegate
    }

    var body: some Scene {
        WindowGroup {
            RootView(repository: repository, notifications: notifications, analytics: analytics)
        }
    }
}
