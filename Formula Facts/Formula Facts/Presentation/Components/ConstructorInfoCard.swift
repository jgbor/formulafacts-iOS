import SwiftUI

struct ConstructorInfoCard: View {
    let constructor: Constructor
    let firstSeason: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(constructor.name)
                .font(.title2.weight(.semibold))

            if let nationality = constructor.nationality {
                Text("Nationality: \(nationality)")
            }
            if let firstSeason {
                Text("First season: \(String(firstSeason))")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.black))
    }
}
