//
//  JolpicaPath.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 21..
//

import Foundation

enum JolpicaPath {
    static func build(
        year: Int?,
        round: Int? = nil,
        driverId: String? = nil,
        constructorId: String? = nil,
        resource: String
    ) -> String {
        let filterSegment: String?
        if let driverId {
            filterSegment = "drivers/\(driverId)"
        } else if let constructorId {
            filterSegment = "constructors/\(constructorId)"
        } else {
            filterSegment = nil
        }
        
        let array = [
            year.map(String.init) ?? "current",
            round.map(String.init),
            filterSegment,
            resource
        ]
        return array.compactMap { $0 }.joined(separator: "/") + "/"
    }
}
