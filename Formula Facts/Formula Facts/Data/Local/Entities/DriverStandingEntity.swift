//
//  DriverStandingEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class DriverStandingEntity {
    #Unique<DriverStandingEntity>([\.season, \.position])

    var season: Int
    var position: Int
    var positionText: String
    var points: Double
    var wins: Int

    var driver: DriverEntity
    @Relationship(inverse: \ConstructorEntity.driverStandings) var constructors: [ConstructorEntity] = []

    init(
        season: Int,
        position: Int,
        positionText: String,
        points: Double,
        wins: Int,
        driver: DriverEntity
    ) {
        self.season = season
        self.position = position
        self.positionText = positionText
        self.points = points
        self.wins = wins
        self.driver = driver
    }
}

extension DriverStandingEntity {
    /// The driver must be the stored entity. Set `constructors` afterwards (see the store).
    convenience init(_ standing: Standing, season: Int, driver: DriverEntity) {
        self.init(
            season: season,
            position: standing.position,
            positionText: standing.positionText,
            points: standing.points,
            wins: standing.wins,
            driver: driver
        )
    }

    func toStanding() -> Standing {
        Standing(
            position: position,
            positionText: positionText,
            points: points,
            wins: wins,
            driver: driver.toDriver(),
            constructors: constructors.map { $0.toConstructor() },
            constructor: nil
        )
    }
}
