//
//  SeasonEntity.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 23..
//

import Foundation
import SwiftData

@Model
final class SeasonEntity {
    @Attribute(.unique) var year: Int
    var url: URL?
    
    @Relationship(inverse: \DriverEntity.seasons) var drivers: [DriverEntity] = []
    @Relationship(inverse: \ConstructorEntity.seasons) var constructors: [ConstructorEntity] = []

    init(year: Int, url: URL?) {
        self.year = year
        self.url = url
    }
}

extension SeasonEntity {
    convenience init(_ season: Season) {
        self.init(year: season.year, url: season.url)
    }

    func toSeason() -> Season {
        Season(year: year, url: url)
    }
}
