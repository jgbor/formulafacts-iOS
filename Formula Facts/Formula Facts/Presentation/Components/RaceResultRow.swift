import SwiftUI

struct RaceResultRow: View {
    let result: RaceResult

    var body: some View {
        ResultRow(
            position: result.positionText,
            circleColor: colors.circle,
            textColor: colors.text,
            driver: result.driver,
            constructor: result.constructor
        ) {
            Text(result.raceTime ?? "")

            if let points = result.points, points > 0 {
                Text("\(points.formatted()) \(points == 1 ? "point" : "points")")
            }
        }
    }

    private var colors: (circle: Color, text: Color) {
        switch result.position {
        case 1: (.gold, .black)
        case 2: (.silver, .black)
        case 3: (.bronze, .black)
        default:
            if (result.points ?? 0) > 0 {
                (.f1Red, .onF1Red)
            } else {
                (Color(.systemBackground), .primary)
            }
        }
    }
}
