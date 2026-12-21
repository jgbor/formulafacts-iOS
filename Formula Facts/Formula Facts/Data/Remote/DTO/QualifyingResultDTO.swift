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

    func toQualifyingResult() throws -> QualifyingResult {
        guard let parsedNumber = Int(number) else {
            throw MappingError.invalidNumber(number)
        }
        return QualifyingResult(
            position: position.flatMap { Int($0) },
            number: parsedNumber,
            driver: driver.toDriver(),
            constructor: constructor?.toConstructor(),
            q1Time: q1,
            q2Time: q2,
            q3Time: q3
        )
    }
}
