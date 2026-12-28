import SwiftUI

struct ParticipantSeasonCard<Content: View>: View {
    let year: Int
    let standing: Standing?
    let isLoading: Bool
    @Binding var isExpanded: Bool
    @ViewBuilder let content: Content

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(spacing: 8) {
                content
            }
            .padding(.top, 8)
        } label: {
            header
        }
        .tint(.primary)
        .padding(12)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 16))
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(String(year))
                    .font(.subheadline.weight(.semibold))

                if isLoading {
                    ProgressView()
                } else if let standing {
                    Text("Placement: \(standing.positionText), \(standing.points.formatted()) \(standing.points == 1 ? "point" : "points")")
                        .font(.subheadline)
                }
            }

            Spacer()

            if standing?.position == 1 && year != Calendar.current.component(.year, from: .now) {
                Image(systemName: "trophy.fill")
                    .foregroundStyle(Color.gold)
            }
        }
        .foregroundStyle(.primary)
        .frame(minHeight: 40)
    }
}
