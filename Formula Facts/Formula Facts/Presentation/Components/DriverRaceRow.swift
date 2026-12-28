import SwiftUI

struct DriverRaceRow: View {
    let grandPrix: GrandPrix

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Round \(grandPrix.round)")
                    .font(.caption)

                Text(grandPrix.name.replacingOccurrences(of: "Grand Prix", with: "GP"))
                    .fontWeight(.semibold)

                if let team = result?.constructor?.name {
                    Text("Team: \(team)")
                        .font(.subheadline)
                }
            }

            Spacer()

            if let result {
                VStack(alignment: .trailing) {
                    Text("Result: \(position(of: result))")
                        .fontWeight(.bold)

                    if let points = result.points {
                        Text("\(points.formatted()) \(points == 1 ? "point" : "points")")
                    }
                }
                .font(.subheadline)
            }

            Image(systemName: "chevron.right")
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(12)
        .foregroundStyle(Color.onF1Red)
        .background(Color.f1Red, in: RoundedRectangle(cornerRadius: 12))
    }

    private var result: RaceResult? {
        grandPrix.raceResults?.first
    }

    private func position(of result: RaceResult) -> String {
        Int(result.positionText) != nil ? "P\(result.positionText)" : result.positionText
    }
}
