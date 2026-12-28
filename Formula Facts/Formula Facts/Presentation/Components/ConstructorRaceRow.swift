import SwiftUI

struct ConstructorRaceRow: View {
    let grandPrix: GrandPrix

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Round \(grandPrix.round)")
                    .font(.caption)

                Text(grandPrix.name.replacingOccurrences(of: "Grand Prix", with: "GP"))
                    .fontWeight(.semibold)

                if let points = combinedPoints {
                    Text("\(points.formatted()) \(points == 1 ? "point" : "points")")
                        .font(.subheadline)
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                ForEach(grandPrix.raceResults ?? [], id: \.driver.id) { result in
                    Text("\(result.driver.fullName): \(position(of: result))")
                        .font(.subheadline.weight(.semibold))
                }
            }

            Image(systemName: "chevron.right")
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(12)
        .foregroundStyle(Color.onF1Red)
        .background(Color.f1Red, in: RoundedRectangle(cornerRadius: 12))
    }

    private var combinedPoints: Double? {
        grandPrix.raceResults?.reduce(0) { $0 + ($1.points ?? 0) }
    }

    private func position(of result: RaceResult) -> String {
        Int(result.positionText) != nil ? "P\(result.positionText)" : result.positionText
    }
}
