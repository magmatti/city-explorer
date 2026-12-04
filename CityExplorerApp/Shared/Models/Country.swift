struct Country: Identifiable, Hashable {
    var id: String { countryCode }
    let countryCode: String
    let name: String
    let flagEmoji: String?
}
