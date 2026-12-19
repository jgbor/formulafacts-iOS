import Foundation

struct StandingsListDTO: Decodable {
    let season: String
    let round: String
    let driverStandings: [StandingDTO]?
    let constructorStandings: [StandingDTO]?

    enum CodingKeys: String, CodingKey {
        case season, round
        case driverStandings = "DriverStandings"
        case constructorStandings = "ConstructorStandings"
    }
}
