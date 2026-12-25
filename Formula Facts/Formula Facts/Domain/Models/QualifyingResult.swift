nonisolated struct QualifyingResult: Identifiable, Equatable, Hashable {
    let position: Int?
    let number: Int
    let driver: Driver
    let constructor: Constructor?
    let q1Time: String?
    let q2Time: String?
    let q3Time: String?

    var id: String { driver.id }
}
