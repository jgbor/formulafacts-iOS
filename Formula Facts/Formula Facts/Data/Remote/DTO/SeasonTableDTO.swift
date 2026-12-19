import Foundation

struct SeasonTableDTO: Decodable {
    let seasons: [SeasonDTO]?

    enum CodingKeys: String, CodingKey {
        case seasons = "Seasons"
    }
}
