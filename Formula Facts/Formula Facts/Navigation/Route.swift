//
//  Route.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import Foundation

enum Route: Hashable {
    case grandPrix(GrandPrix)
    case season(year: Int)
    case driver(Driver)
    case constructor(Constructor)
}
