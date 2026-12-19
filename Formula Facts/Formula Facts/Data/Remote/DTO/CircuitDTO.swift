import Foundation

struct CircuitDTO: Decodable {
    let circuitId: String
    let url: String
    let circuitName: String
    let location: LocationDTO?

    enum CodingKeys: String, CodingKey {
        case circuitId, url, circuitName
        case location = "Location"
    }
}
