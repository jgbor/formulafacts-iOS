//
//  RaceEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class RaceEntity {
    #Unique<RaceEntity>([\.season, \.round])

    var season: Int
    var round: Int
    var name: String
    var url: URL?

    // The circuit is flattened into columns, like Android's @Embedded CircuitEntity.
    var circuitId: String?
    var circuitName: String?
    var circuitUrl: URL?
    var circuitCountry: String?
    var circuitCity: String?

    var startTime: Date
    var qualifyingTime: Date?
    var sprintTime: Date?
    var firstPracticeTime: Date?
    var secondPracticeTime: Date?
    var thirdPracticeTime: Date?
    var sprintQualifyingTime: Date?
    var sprintShootoutTime: Date?

    init(
        season: Int,
        round: Int,
        name: String,
        url: URL?,
        circuitId: String?,
        circuitName: String?,
        circuitUrl: URL?,
        circuitCountry: String?,
        circuitCity: String?,
        startTime: Date,
        qualifyingTime: Date?,
        sprintTime: Date?,
        firstPracticeTime: Date?,
        secondPracticeTime: Date?,
        thirdPracticeTime: Date?,
        sprintQualifyingTime: Date?,
        sprintShootoutTime: Date?
    ) {
        self.season = season
        self.round = round
        self.name = name
        self.url = url
        self.circuitId = circuitId
        self.circuitName = circuitName
        self.circuitUrl = circuitUrl
        self.circuitCountry = circuitCountry
        self.circuitCity = circuitCity
        self.startTime = startTime
        self.qualifyingTime = qualifyingTime
        self.sprintTime = sprintTime
        self.firstPracticeTime = firstPracticeTime
        self.secondPracticeTime = secondPracticeTime
        self.thirdPracticeTime = thirdPracticeTime
        self.sprintQualifyingTime = sprintQualifyingTime
        self.sprintShootoutTime = sprintShootoutTime
    }
}

extension RaceEntity {
    convenience init(_ grandPrix: GrandPrix) {
        self.init(
            season: grandPrix.season,
            round: grandPrix.round,
            name: grandPrix.name,
            url: grandPrix.url,
            circuitId: grandPrix.circuit?.id,
            circuitName: grandPrix.circuit?.name,
            circuitUrl: grandPrix.circuit?.url,
            circuitCountry: grandPrix.circuit?.country,
            circuitCity: grandPrix.circuit?.city,
            startTime: grandPrix.startTime,
            qualifyingTime: grandPrix.qualifyingTime,
            sprintTime: grandPrix.sprintTime,
            firstPracticeTime: grandPrix.firstPracticeTime,
            secondPracticeTime: grandPrix.secondPracticeTime,
            thirdPracticeTime: grandPrix.thirdPracticeTime,
            sprintQualifyingTime: grandPrix.sprintQualifyingTime,
            sprintShootoutTime: grandPrix.sprintShootoutTime
        )
    }

    // Results are stored separately, so they stay nil here.
    func toGrandPrix() -> GrandPrix {
        GrandPrix(
            season: season,
            round: round,
            name: name,
            url: url,
            circuit: toCircuit(),
            startTime: startTime,
            qualifyingTime: qualifyingTime,
            sprintTime: sprintTime,
            firstPracticeTime: firstPracticeTime,
            secondPracticeTime: secondPracticeTime,
            thirdPracticeTime: thirdPracticeTime,
            sprintQualifyingTime: sprintQualifyingTime,
            sprintShootoutTime: sprintShootoutTime
        )
    }

    // A circuit needs at least an id and a name, like in the domain struct.
    private func toCircuit() -> Circuit? {
        guard let circuitId, let circuitName else { return nil }
        return Circuit(
            id: circuitId,
            name: circuitName,
            url: circuitUrl,
            country: circuitCountry,
            city: circuitCity
        )
    }
}
