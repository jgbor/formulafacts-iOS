import SwiftUI

struct GrandPrixView: View {
    let grandPrix: GrandPrix

    var body: some View {
        // Sessions and results come here
        Text("Round \(grandPrix.round), \(String(grandPrix.season))")
            .navigationTitle(grandPrix.name)
            .navigationBarTitleDisplayMode(.inline)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        GrandPrixView(grandPrix: Sample.previousGrandPrix)
    }
}
#endif
