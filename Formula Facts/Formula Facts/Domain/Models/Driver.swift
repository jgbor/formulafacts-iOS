//
//  Driver.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 16..
//

import Foundation

nonisolated struct Driver: Identifiable, Equatable, Hashable {
    let id: String
    let permanentNumber: Int?
    let code: String?
    let url: URL?
    let givenName: String
    let familyName: String
    let dateOfBirth: Date?
    let nationality: String?
    var fullName: String {
        "\(givenName) \(familyName)"
    }
}
