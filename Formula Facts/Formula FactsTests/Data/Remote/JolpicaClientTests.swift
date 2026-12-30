//
//  JolpicaClientTests.swift
//  Formula FactsTests
//
//  Created by Jeges Gábor on 2026. 12. 20..
//

import Foundation
import Testing
@testable import Formula_Facts

@Suite(.serialized)
struct JolpicaClientTests {
    private let minimalJSON = #"{"MRData":{"limit":"2","offset":"0","total":"24"}}"#
    
    @MainActor
    private func makeClient() -> JolpicaClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        return JolpicaClient(session: URLSession(configuration: config))
    }
    
    private func response(for request: URLRequest, status: Int) -> HTTPURLResponse {
        HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
    }
    
    @MainActor
    @Test func fetchRequestsTheRightURLAndDecodesTheBody() async throws {
        var requestedURL: URL?
        StubURLProtocol.handler = { request in
            requestedURL = request.url
            return (response(for: request, status: 200), Data(minimalJSON.utf8))
        }
        
        let result = try await makeClient().fetch(path: "2024/driverstandings/", limit: 2)
        
        #expect(requestedURL?.absoluteString == "https://api.jolpi.ca/ergast/f1/2024/driverstandings/?limit=2")
        #expect(result.data.total == "24")
    }
    
    @MainActor
    @Test func fetchThrowsBadStatusForServerErrors() async {
        StubURLProtocol.handler = { request in
            (response(for: request, status: 500), Data())
        }
        
        do {
            _ = try await makeClient().fetch(path: "2024/driverstandings/")
            Issue.record("Expected an error, but fetch succeeded")
        } catch JolpicaError.badStatus(let code) {
            #expect(code == 500)
        } catch {
            Issue.record("Wrong error: \(error)")
        }
    }

    private func driversPage(ids: [String], limit: String, offset: String, total: String) -> Data {
        let drivers = ids
            .map { #"{"driverId":"\#($0)","givenName":"G","familyName":"F"}"# }
            .joined(separator: ",")
        let json = #"{"MRData":{"limit":"\#(limit)","offset":"\#(offset)","total":"\#(total)","DriverTable":{"Drivers":[\#(drivers)]}}}"#
        return Data(json.utf8)
    }

    @MainActor
    @Test func fetchAllMergesAllPagesInOrder() async throws {
        var requestCount = 0
        StubURLProtocol.handler = { request in
            requestCount += 1
            let offset = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?
                .queryItems?.first { $0.name == "offset" }?.value ?? "0"
            let body = offset == "0"
                ? driversPage(ids: ["a", "b"], limit: "2", offset: "0", total: "3")
                : driversPage(ids: ["c"], limit: "2", offset: "2", total: "3")
            return (response(for: request, status: 200), body)
        }

        let ids = try await makeClient().fetchAll(path: "drivers/") { page in
            page.data.driverTable?.drivers.map(\.driverId) ?? []
        }

        #expect(ids == ["a", "b", "c"])
        #expect(requestCount == 2)
    }

    @MainActor
    @Test func fetchAllThrowsWhenServerReportsZeroLimit() async {
        StubURLProtocol.handler = { request in
            (response(for: request, status: 200), driversPage(ids: ["a"], limit: "0", offset: "0", total: "5"))
        }

        do {
            _ = try await makeClient().fetchAll(path: "drivers/") { page in
                page.data.driverTable?.drivers ?? []
            }
            Issue.record("Expected an error, but fetchAll succeeded")
        } catch JolpicaError.invalidPagination {
            // expected
        } catch {
            Issue.record("Wrong error: \(error)")
        }
    }

    // Here because this suite is serialized and StubURLProtocol has one shared handler.
    @MainActor
    @Test func partlyStoredSeasonsAreOnlyAFallback() async throws {
        let store = LocalStore(modelContainer: try .formulaFacts(inMemory: true))
        let team = Constructor(id: "mercedes", url: nil, name: "Mercedes", nationality: nil)
        try await store.save(seasons: [Season(year: 2026, url: nil)], of: team)
        let repository = DefaultFormulaOneRepository(
            service: JolpicaService(client: makeClient()), store: store)
        let allSeasons = #"{"MRData":{"limit":"100","offset":"0","total":"2","SeasonTable":{"Seasons":[{"season":"1954"},{"season":"2026"}]}}}"#

        StubURLProtocol.handler = { request in
            (response(for: request, status: 500), Data())
        }
        var offline: [[Int]] = []
        for try await seasons in repository.seasonsOfConstructor(team) {
            offline.append(seasons.map(\.year))
        }

        StubURLProtocol.handler = { request in
            (response(for: request, status: 200), Data(allSeasons.utf8))
        }
        var online: [[Int]] = []
        for try await seasons in repository.seasonsOfConstructor(team) {
            online.append(seasons.map(\.year))
        }

        #expect(offline == [[2026]])
        #expect(online == [[1954, 2026]])
    }
}
