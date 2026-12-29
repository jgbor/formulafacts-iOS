import SwiftUI

private struct Session: Identifiable {
    let name: LocalizedStringResource
    let startTime: Date
    var raceResults: [RaceResult] = []
    var qualifyingResults: [QualifyingResult] = []

    var id: String { "\(name.key) \(startTime)" }
}

struct GrandPrixView: View {
    @State private var vm: GrandPrixViewModel
    
    private var grandPrix: GrandPrix { vm.state.grandPrix }

    init(vm: GrandPrixViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                GrandPrixInfoCard(grandPrix: grandPrix)

                ForEach(sessions) { session in
                    SessionCard(
                        name: session.name,
                        startTime: session.startTime,
                        raceResults: session.raceResults,
                        qualifyingResults: session.qualifyingResults
                    )
                }
            }
            .padding()
        }.overlay {
            if vm.state.isLoading {
                ProgressView()
            }
        }
        .task {
            await vm.send(.load)
        }
        .noConnectionBar {
            await vm.send(.load)
        }
        .f1NavigationBar(grandPrix.name)
        .toolbar {
            if let url = grandPrix.url {
                Link(destination: url) {
                    Image(systemName: "arrow.up.forward.square")
                }
            }
        }
    }

    // Same order as on Android. A weekend without a session has nil for it.
    private var sessions: [Session] {
        let all: [Session?] = [
            session("FP1", grandPrix.firstPracticeTime),
            session("FP2", grandPrix.secondPracticeTime),
            session("FP3", grandPrix.thirdPracticeTime),
            session("Sprint qualifying", grandPrix.sprintQualifyingTime),
            session("Sprint qualifying", grandPrix.sprintShootoutTime),
            session("Sprint race", grandPrix.sprintTime, race: grandPrix.sprintResults),
            session("Qualifying", grandPrix.qualifyingTime, qualifying: grandPrix.qualifyingResults),
            session("Grand Prix", grandPrix.startTime, race: grandPrix.raceResults),
        ]
        return all.compactMap { $0 }
    }

    private func session(
        _ name: LocalizedStringResource,
        _ startTime: Date?,
        race: [RaceResult]? = nil,
        qualifying: [QualifyingResult]? = nil
    ) -> Session? {
        startTime.map {
            Session(name: name, startTime: $0, raceResults: race ?? [], qualifyingResults: qualifying ?? [])
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        GrandPrixView(vm: GrandPrixViewModel(
            grandPrix: Sample.previousGrandPrix,
            repository: FakeFormulaOneRepository(),
            analytics: FakeAnalyticsTracker()
        ))
    }
}
#endif
