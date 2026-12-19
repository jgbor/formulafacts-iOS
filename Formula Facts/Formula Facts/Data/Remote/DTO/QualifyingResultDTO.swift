import Foundation

struct QualifyingResultDTO: Decodable {
    let number: String
    let position: String?
    let driver: DriverDTO
    let constructor: ConstructorDTO?
    let q1: String?
    let q2: String?
    let q3: String?

    enum CodingKeys: String, CodingKey {
        case number, position
        case driver = "Driver"
        case constructor = "Constructor"
        case q1 = "Q1"
        case q2 = "Q2"
        case q3 = "Q3"
    }
}
