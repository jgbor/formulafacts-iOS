//
//  FormulaOneRepository.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 17..
//

import Foundation

typealias DataStream<Value> = AsyncThrowingStream<Value, Error>

protocol FormulaOneRepository {
    func nextGrandPrix() -> DataStream<GrandPrix?>
    
    func previousGrandPrix() -> DataStream<GrandPrix>
    
    func driverStandings(year: Int?) -> DataStream<[Standing]>
    
    func constructorStandings(year: Int?) -> DataStream<[Standing]>
    
    func racesOfSeason(year: Int?) -> DataStream<[GrandPrix]>
    
    func raceResultsOfSeason(
        year: Int?,
        driverId: String?,
        constructorId: String?
    ) -> DataStream<[GrandPrix]>
    
    func allSeasons() -> DataStream<[Season]>

    func driversOfSeason(year: Int?) -> DataStream<[Driver]>

    func constructorsOfSeason(year: Int?) -> DataStream<[Constructor]>

    func resultsOfGrandPrix(
        year: Int,
        round: Int,
        driverId: String?,
        constructorId: String?
    ) -> DataStream<GrandPrix?>

    func seasonsOfDriver(_ driver: Driver) -> DataStream<[Season]>

    func seasonsOfConstructor(_ constructor: Constructor) -> DataStream<[Season]>
}

// default parameter value functions
extension FormulaOneRepository {
    func driverStandings() -> DataStream<[Standing]> {
        driverStandings(year: nil)
    }
    
    func constructorStandings() -> DataStream<[Standing]> {
        constructorStandings(year: nil)
    }
    
    func racesOfSeason() -> DataStream<[GrandPrix]> {
        racesOfSeason(year: nil)
    }

    func driversOfSeason() -> DataStream<[Driver]> {
        driversOfSeason(year: nil)
    }

    func constructorsOfSeason() -> DataStream<[Constructor]> {
        constructorsOfSeason(year: nil)
    }

    func resultsOfGrandPrix(year: Int, round: Int) -> DataStream<GrandPrix?> {
        resultsOfGrandPrix(year: year, round: round, driverId: nil, constructorId: nil)
    }
}
