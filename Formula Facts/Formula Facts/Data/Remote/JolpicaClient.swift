//
//  JolpicaClient.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 20..
//

import Foundation

enum JolpicaError: Error {
    case invalidURL
    case invalidResponse
    case badStatus(Int)
    case invalidPagination
}

final class JolpicaClient {
    private let session: URLSession
    private let baseURL: URL
    
    init(
        session: URLSession = .shared,
        baseURL: URL = URL(string: "https://api.jolpi.ca/ergast/f1/")!
    ) {
        self.session = session
        self.baseURL = baseURL
    }
    
    func fetch(
        path: String,
        limit: Int? = 100,
        offset: Int? = nil
    ) async throws -> JolpicaResponseDTO {
        let url = try makeURL(path: path, limit: limit, offset: offset)
        
        var (data, http) = try await load(url)

        // 429: too many requests at once, so wait and try again
        var retries = 0
        while http.statusCode == 429 && retries < 5 {
            let seconds = http.value(forHTTPHeaderField: "Retry-After").flatMap(Double.init) ?? 1
            try await Task.sleep(for: .seconds(min(seconds, 5)))
            (data, http) = try await load(url)
            retries += 1
        }

        guard (200..<300).contains(http.statusCode) else {
            throw JolpicaError.badStatus(http.statusCode)
        }
        
        return try JSONDecoder().decode(JolpicaResponseDTO.self, from: data)
    }
    
    private func load(_ url: URL) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(from: url)

        guard let http = response as? HTTPURLResponse else {
            throw JolpicaError.invalidResponse
        }
        return (data, http)
    }

    func makeURL(path: String, limit: Int?, offset: Int?) throws -> URL {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else {
            throw JolpicaError.invalidURL
        }
                
        var items: [URLQueryItem] = []
        if let limit {
            items.append(URLQueryItem(name: "limit", value: String(limit)))
        }
        if let offset {
            items.append(URLQueryItem(name: "offset", value: String(offset)))
        }
        components.queryItems = items.isEmpty ? nil : items
        
        guard let url = components.url else {
            throw JolpicaError.invalidURL
        }
        return url
    }
    
    func fetchAll<Item>(
        path: String,
        transformResponse: (JolpicaResponseDTO) -> [Item]
    ) async throws -> [Item] {
        var items: [Item] = []
        var offset = 0
        var totalCheck = 0
        repeat {
            let response = try await fetch(path: path, offset: offset)
            items.append(contentsOf: transformResponse(response))
            guard let pageOffset = Int(response.data.offset),
                  let pageLimit = Int(response.data.limit),
                  pageLimit > 0,
                  let total = Int(response.data.total) else {
                throw JolpicaError.invalidPagination
            }
            offset = pageOffset + pageLimit
            totalCheck = total
        } while totalCheck > offset
        return items
    }
}
