import Foundation

struct LocationDTO: Decodable {
    let lat: String
    let long: String
    let locality: String
    let country: String
}
