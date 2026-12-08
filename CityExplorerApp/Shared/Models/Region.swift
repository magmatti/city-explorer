struct Region: Codable, Identifiable {
    var id: String { "\(countryCode):\(code)" }
    let code: String
    let name: String
    let countryCode: String
    var capitalName: String
}
