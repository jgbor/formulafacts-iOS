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
    // A SwiftData array has no guaranteed order, so the team order is kept separately.
    var constructorIds: [String] = []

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
    /// The driver must be the stored entity. Set the teams afterwards with `update`.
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

    /// Copies the values. The season and position identify the row, so they stay.
    func update(from standing: Standing, driver: DriverEntity, constructors: [ConstructorEntity]) {
        positionText = standing.positionText
        points = standing.points
        wins = standing.wins
        self.driver = driver
        self.constructors = constructors
        constructorIds = constructors.map(\.constructorId)
    }
    
    func toStanding() -> Standing {
        let ordered = constructorIds.compactMap { id in
            constructors.first { $0.constructorId == id }
        }
        return Standing(
            position: position,
            positionText: positionText,
            points: points,
            wins: wins,
            driver: driver.toDriver(),
            constructors: ordered.map { $0.toConstructor() },
            constructor: nil
        )
    }
}
