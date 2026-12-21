//
//  DriverDTO.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 19..
//

import Foundation

struct DriverDTO: Decodable {
    let driverId: String
    let permanentNumber: String?
    let code: String?
    let url: String?
    let givenName: String
    let familyName: String
    let dateOfBirth: String?
    let nationality: String?
    
    func toDriver() -> Driver {
        Driver(
            id: driverId,
            permanentNumber: permanentNumber.flatMap { Int($0) },
            code: code,
            url: url.flatMap { URL(string: $0) },
            givenName: givenName,
            familyName: familyName,
            dateOfBirth: ApiDate.parse(dateOfBirth),
            nationality: nationality
        )
    }
}
