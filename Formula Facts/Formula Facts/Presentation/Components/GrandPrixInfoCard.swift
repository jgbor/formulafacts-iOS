//
//  GrandPrixInfoCard.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 27..
//

import SwiftUI

struct GrandPrixInfoCard: View {
    let grandPrix: GrandPrix

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(String(grandPrix.season)), Round \(grandPrix.round)")
                .font(.subheadline)

            Text(grandPrix.name.replacingOccurrences(of: "Grand Prix", with: "GP"))
                .font(.largeTitle)

            if let circuit = grandPrix.circuit {
                Text("Circuit: \(circuit.name)")
                    .font(.subheadline)

                if let city = circuit.city {
                    Text("City: \([city, circuit.country].compactMap { $0 }.joined(separator: ", "))")
                        .font(.title3)
                }
            }

            Text("Date: \(weekend)")
                .font(.title3)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .foregroundStyle(Color.onF1Red)
        .background(Color.f1Red, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.black))
    }

    private var weekend: String {
        let raceDay = grandPrix.startTime
        let firstDay = Calendar.current.date(byAdding: .day, value: -2, to: raceDay) ?? raceDay

        let formatter = DateFormatter()
        formatter.dateFormat = "d.M."
        return "\(formatter.string(from: firstDay)) - \(formatter.string(from: raceDay))"
    }
}
