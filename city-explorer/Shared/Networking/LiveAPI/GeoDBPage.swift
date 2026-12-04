struct GeoDBPage<T: Decodable>: Decodable {
    let data: [T]
    let metadata: Meta?
    struct Meta: Decodable { let totalCount: Int? }
    var total: Int { metadata?.totalCount ?? data.count }
}
