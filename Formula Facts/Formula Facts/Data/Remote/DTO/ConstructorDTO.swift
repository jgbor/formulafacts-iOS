//
//  ConstructorDTO.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 19..
//

import Foundation

struct ConstructorDTO: Decodable {
    let constructorId: String
    let url: String?
    let name: String
    let nationality: String?

    func toConstructor() -> Constructor {
        Constructor(
            id: constructorId,
            url: url.flatMap { URL(string: $0) },
            name: name,
            nationality: nationality
        )
    }
}
