import Network
import SwiftUI

extension View {
    func noConnectionBar(onRefresh: @escaping () async -> Void) -> some View {
        modifier(NoConnectionBar(onRefresh: onRefresh))
    }
}

private struct NoConnectionBar: ViewModifier {
    let onRefresh: () async -> Void

    @State private var isOffline = false
    @State private var showsRefresh = false

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                bar
            }
            .task {
                for await path in NWPathMonitor() {
                    let offline = path.status != .satisfied
                    if offline {
                        showsRefresh = false
                    } else if isOffline {
                        showsRefresh = true
                    }
                    isOffline = offline
                }
            }
    }

    @ViewBuilder
    private var bar: some View {
        if isOffline {
            Text("No connection, data can be outdated")
                .frame(maxWidth: .infinity)
                .foregroundStyle(.black)
                .background(.yellow)
        } else if showsRefresh {
            Button {
                showsRefresh = false
                Task { await onRefresh() }
            } label: {
                Text("Tap \(Text("here").foregroundStyle(Color.f1Red).underline()) to refresh")
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.black)
                    .background(.green)
            }
            .buttonStyle(.plain)
        }
    }
}
