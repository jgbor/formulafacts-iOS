import Foundation

/// The date and time of a session such as qualifying or a practice.
struct StartTimeDTO: Decodable {
    let date: String
    let time: String?
}
