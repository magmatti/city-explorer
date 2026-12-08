import Foundation

struct FavoriteCity: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let countryCode: String
    let region: String?
    var latitude: Double? = nil
    var longitude: Double? = nil
    var population: Int? = nil
    var timezone: String? = nil
    var addedAt: Date = Date()
}
