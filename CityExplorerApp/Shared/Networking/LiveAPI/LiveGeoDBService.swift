import Foundation
import Combine

private actor RequestGate {
    
    private var lastFire: Date = .distantPast
    let minInterval: TimeInterval
    init(minInterval: TimeInterval) { self.minInterval = minInterval }
    
    func wait() async throws {
        let now = Date()
        let previous = lastFire
        let slot = max(now, previous.addingTimeInterval(minInterval))
        lastFire = slot
        let delay = slot.timeIntervalSince(now)
        guard delay > 0 else { return }
        do {
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        } catch {
            if lastFire == slot { lastFire = previous }
            throw error
        }
    }
}

private actor DetailCache {
    
    private var items: [String: City] = [:]
    
    func get(_ id: String) -> City? { items[id] }
    func set(_ city: City, for id: String) { items[id] = city }
}

private final class TaskHolder {
    var task: Task<Void, Never>?
}

final class LiveGeoDBService: GeoDBService {
    
    private let session = URLSession.shared
    private let gate = RequestGate(minInterval: 1.1)
    private let detailCache = DetailCache()
    
    // generating flag emoji that are used in HomeView
    private static func generateflagEmoji(from countryCode: String) -> String? {
        let code = countryCode.uppercased()
        guard code.count == 2 else { return nil }
        var scalars = String.UnicodeScalarView()
        for scalar in code.unicodeScalars {
            guard let flagScalar = UnicodeScalar(127397 + scalar.value) else { return nil }
            scalars.append(flagScalar)
        }
        
        return String(scalars)
    }
    
    func fetchCountries(
        limit: Int,
        offset: Int,
        query: String?,
        sortAsc: Bool
    ) -> AnyPublisher<(items: [Country], total: Int), Never> {
        var q: [URLQueryItem] = [
            .init(name: "limit", value: String(limit)),
            .init(name: "offset", value: String(offset)),
            .init(name: "sort", value: sortAsc ? "+name" : "-name")
        ]
        
        if let query, !query.isEmpty {
            q.append(.init(name: "namePrefix", value: query))
        }
        
        return publisher(fallback: (items: [], total: 0)) {
            let page: GeoDBPage<CountryDTO> = try await self.send("geo/countries", query: q)
            let items = page.data.map { dto in Country(
                countryCode: dto.code,
                name: dto.name,
                flagEmoji: Self.generateflagEmoji(from: dto.code))
            }
            
            return (items: items, total: page.total)
        }
    }
    
    func fetchCountryCities(
        countryCode: String,
        limit: Int,
        offset: Int,
        query: String?
    ) -> AnyPublisher<(items: [City], total: Int), Never> {
        let safeLimit = min(limit, 10)
        var q: [URLQueryItem] = [
            .init(name: "types", value: "CITY"),
            .init(name: "sort", value: "-population"),
            .init(name: "limit", value: String(safeLimit)),
            .init(name: "offset", value: String(offset))
        ]
        if let query, !query.isEmpty { q.append(.init(name: "namePrefix", value: query)) }
        
        return publisher(fallback: (items: [], total: 0)) {
            let page: GeoDBPage<CityLiteDTO> =
                try await self.send("geo/countries/\(countryCode)/places", query: q)
            
            let items = page.data.map { lite in
                City(
                    id: String(lite.id),
                    name: lite.name,
                    countryCode: countryCode,
                    regionCode: "",
                    latitude: 0, longitude: 0,
                    population: nil,
                    timezone: nil
                )
            }
            return (items: items, total: page.total)
        }
    }
    
    func getCityDetails(by id: String) -> AnyPublisher<City, Never> {
        let unknown = City(
            id: id, name: "Unknown", countryCode: "", regionCode: "",
            latitude: 0, longitude: 0, population: nil, timezone: nil
        )
        
        return publisher(fallback: unknown) {
            if let cached = await self.detailCache.get(id) { return cached }
            
            let wrapped: GeoDBObject<PlaceDetailDTO> = try await self.send("geo/places/\(id)")
            let det = wrapped.data
            let city = City(
                id: String(det.id ?? Int(id) ?? 0),
                name: det.name,
                countryCode: "",
                regionCode: "",
                latitude: det.latitude,
                longitude: det.longitude,
                population: det.population,
                timezone: det.timezone?.replacingOccurrences(of: "__", with: "/")
            )
            await self.detailCache.set(city, for: id)
            return city
        }
    }
    
    private func send<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        let request = GeoDBAPI.request(path: path, query: query)
        var retries = 0
        
        while true {
            try await gate.wait()
            let (data, response) = try await session.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            
            if (200..<300).contains(status) {
                return try JSONDecoder().decode(T.self, from: data)
            }
            if (status == 429 || status >= 500) && retries < 2 {
                retries += 1
                try await Task.sleep(nanoseconds: 1_500_000_000)
                continue
            }
            throw URLError(.badServerResponse)
        }
    }
    
    private func publisher<Output>(
        fallback: Output,
        _ work: @escaping () async throws -> Output
    ) -> AnyPublisher<Output, Never> {
        Deferred {
            let holder = TaskHolder()
            return Future<Output, Never> { promise in
                holder.task = Task {
                    let value = (try? await work()) ?? fallback
                    if !Task.isCancelled { promise(.success(value)) }
                }
            }
            .handleEvents(receiveCancel: { holder.task?.cancel() })
        }
        .receive(on: RunLoop.main)
        .eraseToAnyPublisher()
    }
}
