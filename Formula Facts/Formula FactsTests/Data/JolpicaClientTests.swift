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
}
