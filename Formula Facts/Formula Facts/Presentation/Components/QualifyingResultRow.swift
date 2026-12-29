import SwiftUI

struct QualifyingResultRow: View {
    let result: QualifyingResult

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ResultRow(
            position: result.position.map(String.init) ?? "",
            circleColor: colors.circle,
            textColor: colors.text,
            driver: result.driver,
            constructor: result.constructor
        ) {
            if let time = result.q3Time {
                lap("Q3", time, isBest: true)
            }
            if let time = result.q2Time {
                lap("Q2", time, isBest: result.q3Time == nil)
            }
            if let time = result.q1Time {
                lap("Q1", time, isBest: result.q2Time == nil)
            }
        }
    }

    // shows how far the driver got: Q3, Q2 or Q1
    private var colors: (circle: Color, text: Color) {
        if result.q2Time == nil {
            (Color(.systemBackground), .primary)
        } else if result.q3Time == nil {
            (colorScheme == .dark ? .gray : .black, .white)
        } else {
            (.f1Red, .onF1Red)
        }
    }

    private func lap(_ session: String, _ time: String, isBest: Bool) -> some View {
        Text("\(session): \(time.isEmpty ? String(localized: "No time") : time)")
            .fontWeight(isBest ? .bold : .regular)
    }
}
