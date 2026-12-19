import Foundation

struct JolpicaResponseDTO: Decodable {
    let data: MRData

    enum CodingKeys: String, CodingKey {
        case data = "MRData"
    }

    struct MRData: Decodable {
        let limit: String
        let offset: String
        let total: String
        // Each endpoint returns exactly one of these tables.
        let standingsTable: StandingsTableDTO?
        let driverTable: DriverTableDTO?
        let constructorTable: ConstructorTableDTO?
        let raceTable: RaceTableDTO?
        let seasonTable: SeasonTableDTO?

        enum CodingKeys: String, CodingKey {
            case limit, offset, total
            case standingsTable = "StandingsTable"
            case driverTable = "DriverTable"
            case constructorTable = "ConstructorTable"
            case raceTable = "RaceTable"
            case seasonTable = "SeasonTable"
        }
    }
}
