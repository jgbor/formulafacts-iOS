import Foundation

struct Circuit: Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let url: URL?
    let country: String?
    let city: String?
}
