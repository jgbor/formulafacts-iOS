import SwiftUI

struct StandingRow: View {
    let standing: Standing
    let title: String
    var subtitle: String? = nil
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            Text(standing.positionText)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.black)
                .frame(width: 44, height: 44)
                .background(medalColor, in: Circle())
                .overlay {
                    if standing.position > 3 {
                        Circle().stroke(.gray.opacity(0.4), lineWidth: 2)
                    }
                }

            VStack(alignment: .leading) {
                Text(title)
                    .fontWeight(.semibold)

                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(colorScheme == .dark ? .primary : .secondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            Spacer()

            Text("\(standing.points.formatted()) \(standing.points == 1 ? "point" : "points")")
                .monospacedDigit()
        }
    }

    private var medalColor: Color {
        switch standing.position {
        case 1: .gold
        case 2: .silver
        case 3: .bronze
        default: .white
        }
    }
}
