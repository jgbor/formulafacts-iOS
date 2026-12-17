import Foundation
import Testing
@testable import Formula_Facts

struct DriverTests {

    @MainActor
    @Test func fullNameJoinsGivenAndFamilyName() {
        let driver = Driver(
            id: "max_verstappen",
            permanentNumber: 33,
            code: "VER",
            url: URL(string: "https://en.wikipedia.org/wiki/Max_Verstappen"),
            givenName: "Max",
            familyName: "Verstappen",
            dateOfBirth: nil,
            nationality: "Dutch"
        )

        #expect(driver.fullName == "Max Verstappen")
    }
}
