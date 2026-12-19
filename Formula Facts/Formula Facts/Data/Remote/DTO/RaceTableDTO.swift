import Foundation

struct RaceTableDTO: Decodable {
    let season: String?
    let races: [GrandPrixDTO]?

    enum CodingKeys: String, CodingKey {
        case season
        case races = "Races"
    }
}
