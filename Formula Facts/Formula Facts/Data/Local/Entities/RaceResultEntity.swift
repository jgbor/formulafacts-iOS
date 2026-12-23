//
//  RaceResultEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

/// Race and sprint results share one table, told apart by `kind`.
enum SessionKind: String {
    case race, sprint
}

@Model
final class RaceResultEntity {
    // `kindRaw` is a String because an enum cannot be part of a unique key.
    #Unique<RaceResultEntity>([\.season, \.round, \.kindRaw, \.position])

    var season: Int
    var round: Int
    var kindRaw: String
    var position: Int
    var positionText: String
    var startPosition: Int?
    var raceTime: String?
    var points: Double?
    var status: String?

    var driver: DriverEntity
    var constructor: ConstructorEntity?

    var kind: SessionKind {
        get { SessionKind(rawValue: kindRaw) ?? .race }
        set { kindRaw = newValue.rawValue }
    }

    init(
        season: Int,
        round: Int,
        kind: SessionKind,
        position: Int,
        positionText: String,
        startPosition: Int?,
        raceTime: String?,
        points: Double?,
        status: String?,
        driver: DriverEntity,
        constructor: ConstructorEntity?
    ) {
        self.season = season
        self.round = round
        self.kindRaw = kind.rawValue
        self.position = position
        self.positionText = positionText
        self.startPosition = startPosition
        self.raceTime = raceTime
        self.points = points
        self.status = status
        self.driver = driver
        self.constructor = constructor
    }
}

extension RaceResultEntity {
    /// The driver and constructor entities must be the stored ones, so the store saves them first.
    convenience init(
        _ result: RaceResult,
        season: Int,
        round: Int,
        kind: SessionKind,
        driver: DriverEntity,
        constructor: ConstructorEntity?
    ) {
        self.init(
            season: season,
            round: round,
            kind: kind,
            position: result.position,
            positionText: result.positionText,
            startPosition: result.startPosition,
            raceTime: result.raceTime,
            points: result.points,
            status: result.status,
            driver: driver,
            constructor: constructor
        )
    }

    func toRaceResult() -> RaceResult {
        RaceResult(
            position: position,
            positionText: positionText,
            driver: driver.toDriver(),
            constructor: constructor?.toConstructor(),
            startPosition: startPosition,
            raceTime: raceTime,
            points: points,
            status: status
        )
    }
}
