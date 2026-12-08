struct PlaceDetailDTO: Decodable {
    let id: Int?
    let name: String
    let region: String?
    let latitude: Double
    let longitude: Double
    let population: Int?
    let timezone: String?
}
