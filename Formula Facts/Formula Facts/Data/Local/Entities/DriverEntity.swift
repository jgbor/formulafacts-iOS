//
//  DriverEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class DriverEntity {
    @Attribute(.unique) var driverId: String
    var givenName: String
    var familyName: String
    var dateOfBirth: Date?
    var permanentNumber: Int?
    var nationality: String?
    var url: URL?
    var code: String?
    
    var seasons: [SeasonEntity] = []

    init(
        driverId: String,
        givenName: String,
        familyName: String,
        dateOfBirth: Date?,
        permanentNumber: Int?,
        nationality: String?,
        url: URL?,
        code: String?
    ) {
        self.driverId = driverId
        self.givenName = givenName
        self.familyName = familyName
        self.dateOfBirth = dateOfBirth
        self.permanentNumber = permanentNumber
        self.nationality = nationality
        self.url = url
        self.code = code
    }
}

extension DriverEntity {
    convenience init(_ driver: Driver) {
        self.init(
            driverId: driver.id,
            givenName: driver.givenName,
            familyName: driver.familyName,
            dateOfBirth: driver.dateOfBirth,
            permanentNumber: driver.permanentNumber,
            nationality: driver.nationality,
            url: driver.url,
            code: driver.code
        )
    }

    /// Copies everything except the id, which identifies the row.
    func update(from driver: Driver) {
        givenName = driver.givenName
        familyName = driver.familyName
        dateOfBirth = driver.dateOfBirth
        permanentNumber = driver.permanentNumber
        nationality = driver.nationality
        url = driver.url
        code = driver.code
    }
    
    func toDriver() -> Driver {
        Driver(
            id: driverId,
            permanentNumber: permanentNumber,
            code: code,
            url: url,
            givenName: givenName,
            familyName: familyName,
            dateOfBirth: dateOfBirth,
            nationality: nationality
        )
    }
}
