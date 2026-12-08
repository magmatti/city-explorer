struct City: Identifiable, Hashable {
    let id: String
    let name: String
    let countryCode: String
    let region: String?
    let latitude: Double
    let longitude: Double
    let population: Int?
    let timezone: String?
}
