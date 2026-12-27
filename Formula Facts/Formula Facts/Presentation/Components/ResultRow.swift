import SwiftUI

struct ResultRow<Trailing: View>: View {
    let position: String
    let circleColor: Color
    let textColor: Color
    let driver: Driver
    let constructor: Constructor?
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            Text(position)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(textColor)
                .frame(width: 28, height: 28)
                .background(circleColor, in: Circle())
                .overlay {
                    Circle().stroke(.gray.opacity(0.4))
                }

            VStack(alignment: .leading) {
                Text(driver.fullName)
                    .fontWeight(.semibold)
                Text(constructor?.name ?? "")
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            Spacer()

            VStack(alignment: .trailing) {
                trailing
            }
            .monospacedDigit()
        }
        .font(.footnote)
        .padding(.vertical, 6)
    }
}
