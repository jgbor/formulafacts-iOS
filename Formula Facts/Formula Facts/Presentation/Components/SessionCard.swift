//
//  SessionCard.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

struct SessionCard: View {
    let name: LocalizedStringResource
    let startTime: Date
    var raceResults: [RaceResult] = []
    var qualifyingResults: [QualifyingResult] = []

    var body: some View {
        Group {
            if raceResults.isEmpty && qualifyingResults.isEmpty {
                header
            } else {
                DisclosureGroup {
                    ForEach(raceResults) { RaceResultRow(result: $0) }
                    ForEach(qualifyingResults) { QualifyingResultRow(result: $0) }
                } label: {
                    header
                }
                .tint(.primary)
            }
        }
        .padding(12)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 16))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name)
                .font(.subheadline.weight(.semibold))

            Text(dayAndTime)
                .font(.subheadline)
        }
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
    }

    // "6.12.  Sunday, 14:00"
    private var dayAndTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")   // English day names
        formatter.dateFormat = "d.M.  EEEE, HH:mm"
        return formatter.string(from: startTime)
    }
}
