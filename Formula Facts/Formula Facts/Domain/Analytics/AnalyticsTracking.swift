import Foundation

nonisolated enum ContentType: String {
    case grandPrix = "grand_prix"
    case season, driver, constructor
}

nonisolated enum AnalyticsEvent: Equatable {
    case notificationsEnabled(NotificationType)
    case notificationTriggered(title: String, message: String)
    case screenViewed(ContentType, id: String, name: String)
}

protocol AnalyticsTracking {
    func track(_ event: AnalyticsEvent)
}
