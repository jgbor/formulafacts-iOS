import Foundation

struct SeasonDTO: Decodable {
    let season: String
    let url: String?
    
    func toSeason() throws -> Season {
        guard let year = Int(season) else { throw MappingError.invalidNumber(season) }
        return Season(year: year, url: url.flatMap { URL(string: $0) })
    }
}
