//
//  QualifyingResultEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class QualifyingResultEntity {
    #Unique<QualifyingResultEntity>([\.season, \.round, \.number])

    var season: Int
    var round: Int
    var number: Int
    var position: Int?
    var q1Time: String?
    var q2Time: String?
    var q3Time: String?

    var driver: DriverEntity
    var constructor: ConstructorEntity?

    init(
        season: Int,
        round: Int,
        number: Int,
        position: Int?,
        q1Time: String?,
        q2Time: String?,
        q3Time: String?,
        driver: DriverEntity,
        constructor: ConstructorEntity?
    ) {
        self.season = season
        self.round = round
        self.number = number
        self.position = position
        self.q1Time = q1Time
        self.q2Time = q2Time
        self.q3Time = q3Time
        self.driver = driver
        self.constructor = constructor
    }
}

extension QualifyingResultEntity {
    /// The driver and constructor entities must be the stored ones, so the store saves them first.
    convenience init(
        _ result: QualifyingResult,
        season: Int,
        round: Int,
        driver: DriverEntity,
        constructor: ConstructorEntity?
    ) {
        self.init(
            season: season,
            round: round,
            number: result.number,
            position: result.position,
            q1Time: result.q1Time,
            q2Time: result.q2Time,
            q3Time: result.q3Time,
            driver: driver,
            constructor: constructor
        )
    }

    func toQualifyingResult() -> QualifyingResult {
        QualifyingResult(
            position: position,
            number: number,
            driver: driver.toDriver(),
            constructor: constructor?.toConstructor(),
            q1Time: q1Time,
            q2Time: q2Time,
            q3Time: q3Time
        )
    }
}
