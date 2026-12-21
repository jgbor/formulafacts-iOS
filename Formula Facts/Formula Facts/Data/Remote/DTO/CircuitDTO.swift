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

    func toCircuit() -> Circuit {
        Circuit(
            id: circuitId,
            name: circuitName,
            url: URL(string: url),
            country: location?.country,
            city: location?.locality
        )
    }
}
