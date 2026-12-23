import Foundation
import Testing
@testable import Formula_Facts

struct StandingsDecodingTests {

    // Real response of GET /2024/driverstandings/?limit=2
    private static let driverStandingsJSON = #"""
        {
          "MRData": {
            "xmlns": "",
            "series": "f1",
            "url": "https://api.jolpi.ca/ergast/f1/2024/driverstandings/",
            "limit": "2",
            "offset": "0",
            "total": "24",
            "StandingsTable": {
              "season": "2024",
              "round": "24",
              "StandingsLists": [
                {
                  "season": "2024",
                  "round": "24",
                  "DriverStandings": [
                    {
                      "position": "1",
                      "positionText": "1",
                      "points": "437",
                      "wins": "9",
                      "Driver": {
                        "driverId": "max_verstappen",
                        "permanentNumber": "3",
                        "code": "VER",
                        "url": "http://en.wikipedia.org/wiki/Max_Verstappen",
                        "givenName": "Max",
                        "familyName": "Verstappen",
                        "dateOfBirth": "1997-09-30",
                        "nationality": "Dutch"
                      },
                      "Constructors": [
                        {
                          "constructorId": "red_bull",
                          "url": "https://en.wikipedia.org/wiki/Red_Bull_Racing",
                          "name": "Red Bull",
                          "nationality": "Austrian"
                        }
                      ]
                    },
                    {
                      "position": "2",
                      "positionText": "2",
                      "points": "374",
                      "wins": "4",
                      "Driver": {
                        "driverId": "norris",
                        "permanentNumber": "1",
                        "code": "NOR",
                        "url": "http://en.wikipedia.org/wiki/Lando_Norris",
                        "givenName": "Lando",
                        "familyName": "Norris",
                        "dateOfBirth": "1999-11-13",
                        "nationality": "British"
                      },
                      "Constructors": [
                        {
                          "constructorId": "mclaren",
                          "url": "https://en.wikipedia.org/wiki/McLaren",
                          "name": "McLaren",
                          "nationality": "British"
                        }
                      ]
                    }
                  ]
                }
              ]
            }
          }
        }
    """#

    @MainActor
    @Test func decodesDriverStandingsResponse() throws {
        let data = Data(Self.driverStandingsJSON.utf8)
        let response = try JSONDecoder().decode(JolpicaResponseDTO.self, from: data)

        #expect(response.data.total == "24")

        let table = try #require(response.data.standingsTable)
        let list = try #require(table.standingsLists.first)
        let standings = try #require(list.driverStandings)
        #expect(standings.count == 2)

        let leader = try #require(standings.first)
        #expect(leader.position == "1")
        #expect(leader.points == "437")
        #expect(leader.wins == "9")
        #expect(leader.driver?.familyName == "Verstappen")
        #expect(leader.constructors?.first?.name == "Red Bull")
    }
}
