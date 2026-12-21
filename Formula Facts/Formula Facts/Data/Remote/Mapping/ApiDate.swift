//
//  ApiDate.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 21..
//

import Foundation

enum ApiDate {
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale =  Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()
    
    private static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        formatter.locale =  Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()
    
    static func parse(_ string: String?) -> Date? {
        string.flatMap { dateFormatter.date(from: $0) }
    }
    
    // Same rules as Android's parseInstant: no date -> nil, no time -> midnight UTC.
    static func parse(date: String?, time: String?) -> Date? {
        guard let date else { return nil }
        return dateTimeFormatter.date(from: "\(date)T\(time ?? "00:00:00Z")")
    }
}
