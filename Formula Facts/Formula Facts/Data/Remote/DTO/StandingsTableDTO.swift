import Foundation

struct StandingsTableDTO: Decodable {
    let season: String
    let standingsLists: [StandingsListDTO]

    enum CodingKeys: String, CodingKey {
        case season
        case standingsLists = "StandingsLists"
    }
}
