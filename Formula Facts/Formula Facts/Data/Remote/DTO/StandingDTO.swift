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
}
