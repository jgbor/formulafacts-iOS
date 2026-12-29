import FirebaseAnalytics

// Event and parameter names are the Android app's, so both report into the same events
struct FirebaseAnalyticsTracker: AnalyticsTracking {
    func track(_ event: AnalyticsEvent) {
        switch event {
        case .notificationsEnabled(let type):
            Analytics.logEvent("SetNotifications", parameters: ["SessionType": "\(type)".uppercased()])
        case .notificationTriggered(let title, let message):
            Analytics.logEvent("notification_triggered", parameters: ["title": title, "message": message])
        case .screenViewed(let contentType, let id, let name):
            Analytics.logEvent(AnalyticsEventViewItem, parameters: [
                AnalyticsParameterItemID: id,
                AnalyticsParameterItemName: name,
                AnalyticsParameterContentType: contentType.rawValue,
            ])
        }
    }
}
