//
//  ConstructorEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class ConstructorEntity {
    @Attribute(.unique) var constructorId: String
    var url: URL?
    var name: String
    var nationality: String?

    var seasons: [SeasonEntity] = []
    // Only here as the inverse of `DriverStandingEntity.constructors`; SwiftData needs it.
    var driverStandings: [DriverStandingEntity] = []

    init(
        constructorId: String,
        url: URL?,
        name: String,
        nationality: String?
    ) {
        self.constructorId = constructorId
        self.url = url
        self.name = name
        self.nationality = nationality
    }
}

extension ConstructorEntity {
    convenience init(_ constructor: Constructor) {
        self.init(
            constructorId: constructor.id,
            url: constructor.url,
            name: constructor.name,
            nationality: constructor.nationality
        )
    }

    /// Copies everything except the id, which identifies the row.
    func update(from constructor: Constructor) {
        url = constructor.url
        name = constructor.name
        nationality = constructor.nationality
    }
    
    func toConstructor() -> Constructor {
        Constructor(
            id: constructorId,
            url: url,
            name: name,
            nationality: nationality
        )
    }
}
