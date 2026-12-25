import Foundation

nonisolated struct Season: Identifiable, Equatable, Hashable {
    let year: Int
    let url: URL?

    var id: Int { year }
}
