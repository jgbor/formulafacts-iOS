//
//  ConstructorStandingEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class ConstructorStandingEntity {
    #Unique<ConstructorStandingEntity>([\.season, \.position])

    var season: Int
    var position: Int
    var positionText: String
    var points: Double
    var wins: Int

    var constructor: ConstructorEntity

    init(
        season: Int,
        position: Int,
        positionText: String,
        points: Double,
        wins: Int,
        constructor: ConstructorEntity
    ) {
        self.season = season
        self.position = position
        self.positionText = positionText
        self.points = points
        self.wins = wins
        self.constructor = constructor
    }
}

extension ConstructorStandingEntity {
    /// The constructor must be the stored entity, so the store saves it first.
    convenience init(_ standing: Standing, season: Int, constructor: ConstructorEntity) {
        self.init(
            season: season,
            position: standing.position,
            positionText: standing.positionText,
            points: standing.points,
            wins: standing.wins,
            constructor: constructor
        )
    }

    func toStanding() -> Standing {
        Standing(
            position: position,
            positionText: positionText,
            points: points,
            wins: wins,
            driver: nil,
            constructors: nil,
            constructor: constructor.toConstructor()
        )
    }
}
