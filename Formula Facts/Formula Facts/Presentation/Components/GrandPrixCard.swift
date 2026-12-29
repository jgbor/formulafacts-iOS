//
//  GrandPrixCard.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

struct GrandPrixCard: View {
    let title: LocalizedStringResource
    let grandPrix: GrandPrix?
    var showsDate = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)

            if let grandPrix {
                Text(grandPrix.name)
                    .font(.title3.bold())

                if let circuit = grandPrix.circuit {
                    Text([circuit.name, circuit.city].compactMap { $0 }.joined(separator: ", "))
                }

                if showsDate {
                    Text(weekend(endingOn: grandPrix.startTime))
                        .font(.subheadline)
                }
            } else {
                Text("No data found at this time")
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)    // shrink long names instead of cutting them
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    // "4.12 - 6.12.2026": from two days before the race to race day
    private func weekend(endingOn raceDay: Date) -> String {
        let firstDay = Calendar.current.date(byAdding: .day, value: -2, to: raceDay) ?? raceDay

        let formatter = DateFormatter()
        formatter.dateFormat = "d.M"
        let first = formatter.string(from: firstDay)

        formatter.dateFormat = "d.M.yyyy"
        return "\(first) - \(formatter.string(from: raceDay))"
    }
}

#if DEBUG
#Preview {
    List {
        GrandPrixCard(title: "Next Grand Prix", grandPrix: Sample.nextGrandPrix, showsDate: true)
            .foregroundStyle(Color.onF1Red)
            .listRowBackground(Color.f1Red)
            .listRowInsets(EdgeInsets())

        GrandPrixCard(title: "Previous Grand Prix", grandPrix: nil)
            .listRowInsets(EdgeInsets())
    }
}
#endif
