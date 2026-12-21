//
//  StandingDTO.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 19..
//

import Foundation

struct StandingDTO: Decodable {
    let position: String?
    let positionText: String
    let points: String
    let wins: String
    let driver: DriverDTO?
    let constructors: [ConstructorDTO]?
    let constructor: ConstructorDTO?
    
    enum CodingKeys: String, CodingKey {
        case position, positionText, points, wins
        case driver = "Driver"
        case constructors = "Constructors"
        case constructor = "Constructor"
    }

    // Like Android's `toStanding(pos)`: a missing `position` falls back to the given one.
    func toStanding(fallbackPosition: Int = 0) throws -> Standing {
        let resolvedPosition: Int
        if let position {
            guard let parsed = Int(position) else {
                throw MappingError.invalidNumber(position)
            }
            resolvedPosition = parsed
        } else {
            resolvedPosition = fallbackPosition
        }
        guard let parsedPoints = Double(points) else {
            throw MappingError.invalidNumber(points)
        }
        guard let parsedWins = Int(wins) else {
            throw MappingError.invalidNumber(wins)
        }
        return Standing(
            position: resolvedPosition,
            positionText: positionText,
            points: parsedPoints,
            wins: parsedWins,
            driver: driver?.toDriver(),
            constructors: constructors?.map { $0.toConstructor() },
            constructor: constructor?.toConstructor()
        )
    }
}
