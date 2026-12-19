import Foundation

struct DriverTableDTO: Decodable {
    let season: String?
    let driverId: String?
    let drivers: [DriverDTO]

    enum CodingKeys: String, CodingKey {
        case season, driverId
        case drivers = "Drivers"
    }
}
