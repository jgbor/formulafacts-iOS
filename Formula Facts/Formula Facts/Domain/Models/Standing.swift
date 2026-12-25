nonisolated struct Standing: Identifiable, Equatable, Hashable {
    let position: Int
    let positionText: String
    let points: Double
    let wins: Int
    // Driver standings have a driver and the teams they drove for;
    // constructor standings have only the constructor.
    let driver: Driver?
    let constructors: [Constructor]?
    let constructor: Constructor?

    // Position is unique within a single standings table.
    var id: Int { position }
}
