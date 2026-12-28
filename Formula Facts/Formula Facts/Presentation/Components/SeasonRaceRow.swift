//
//  SeasonRaceRow.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import SwiftUI

struct SeasonRaceRow: View {
    let grandPrix: GrandPrix

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Round \(grandPrix.round)")
                    .font(.caption)

                Text(grandPrix.name.replacingOccurrences(of: "Grand Prix", with: "GP"))
                    .fontWeight(.semibold)

                if let winner {
                    Text("1st: \(winner)")
                        .font(.caption)
                }
            }

            Spacer()

            Text(grandPrix.circuit?.city ?? "")
                .font(.subheadline.bold())
            Image(systemName: "chevron.right")
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .foregroundStyle(Color.onF1Red)
    }

    private var winner: String? {
        grandPrix.raceResults?.first { $0.position == 1 }?.driver.fullName
    }
}
