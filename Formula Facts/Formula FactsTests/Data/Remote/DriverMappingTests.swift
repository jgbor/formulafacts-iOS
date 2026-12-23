//
//  DriverMappingTests.swift
//  Formula FactsTests
//

import Foundation
import Testing
@testable import Formula_Facts

struct DriverMappingTests {
    private static let verstappenJSON = #"""
    {
      "driverId": "max_verstappen",
      "permanentNumber": "33",
      "code": "VER",
      "url": "http://en.wikipedia.org/wiki/Max_Verstappen",
      "givenName": "Max",
      "familyName": "Verstappen",
      "dateOfBirth": "1997-09-30",
      "nationality": "Dutch"
    }
    """#

    @MainActor
    @Test func mapsAllFieldsOfARealDriver() throws {
        let dto = try JSONDecoder().decode(DriverDTO.self, from: Data(Self.verstappenJSON.utf8))

        let driver = dto.toDriver()

        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try #require(TimeZone(identifier: "UTC"))
        let expectedBirthday = DateComponents(calendar: utc, year: 1997, month: 9, day: 30).date

        #expect(driver.id == "max_verstappen")
        #expect(driver.permanentNumber == 33)
        #expect(driver.url == URL(string: "http://en.wikipedia.org/wiki/Max_Verstappen"))
        #expect(driver.fullName == "Max Verstappen")
        #expect(driver.dateOfBirth == expectedBirthday)
    }

    @MainActor
    @Test func unparsableOrMissingValuesBecomeNil() throws {
        let json = #"""
        {
          "driverId": "someone",
          "permanentNumber": "abc",
          "givenName": "Some",
          "familyName": "One",
          "dateOfBirth": "not a date"
        }
        """#
        let dto = try JSONDecoder().decode(DriverDTO.self, from: Data(json.utf8))

        let driver = dto.toDriver()

        #expect(driver.permanentNumber == nil)
        #expect(driver.dateOfBirth == nil)
        #expect(driver.code == nil)
        #expect(driver.url == nil)
    }
}
