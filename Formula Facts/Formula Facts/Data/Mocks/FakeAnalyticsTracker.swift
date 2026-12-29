#if DEBUG
struct FakeAnalyticsTracker: AnalyticsTracking {
    func track(_ event: AnalyticsEvent) {}
}
#endif
