import Foundation

struct RaceResultDTO: Decodable {
    let number: String
    let position: String
    let positionText: String
    let points: String
    let driver: DriverDTO
    let constructor: ConstructorDTO?
    let grid: String?
    let laps: String?
    let status: String?
    let time: TimeDTO?

    enum CodingKeys: String, CodingKey {
        case number, position, positionText, points, grid, laps, status
        case driver = "Driver"
        case constructor = "Constructor"
        case time = "Time"
    }
}
