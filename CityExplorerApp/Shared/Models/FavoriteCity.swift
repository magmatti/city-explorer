import Foundation

struct FavoriteCity: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let countryCode: String
    let region: String?
    var latitude: Double?
    var longitude: Double?
    var population: Int?
    var timezone: String?
    var addedAt: Date = Date()
}
