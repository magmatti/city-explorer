struct City: Identifiable, Hashable {
    let id: String
    let name: String
    let countryCode: String
    let regionCode: String
    let latitude: Double
    let longitude: Double
    let population: Int?
    let timezone: String?
}
