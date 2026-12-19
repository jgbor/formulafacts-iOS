import Foundation

struct ConstructorTableDTO: Decodable {
    let season: String?
    let constructorId: String?
    let constructors: [ConstructorDTO]

    enum CodingKeys: String, CodingKey {
        case season, constructorId
        case constructors = "Constructors"
    }
}
