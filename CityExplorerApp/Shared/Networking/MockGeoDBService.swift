import Foundation
import Combine

// Used for SwiftUI previews

final class MockGeoDBService: GeoDBService {

    func fetchCountryCities(
        countryCode: String,
        limit: Int,
        offset: Int,
        query: String?
    ) -> AnyPublisher<(items: [City], total: Int), Error> {

        let regions = regionsByCountry[countryCode] ?? []

        var seen = Set<String>()
        let allCities: [City] = regions.compactMap { region in
            let name = region.capitalName
            guard !name.isEmpty, !seen.contains(name) else { return nil }
            seen.insert(name)

            let info = coords[name] ?? CityInfo(0, 0, nil, nil)
            return City(
                id: "mock:\(countryCode):\(name)",
                name: name,
                countryCode: countryCode,
                region: region.name,
                latitude: info.latitude,
                longitude: info.longitude,
                population: info.population,
                timezone: info.timezone
            )
        }

        let filtered = allCities.filter { city in
            guard let query, !query.isEmpty else { return true }
            return city.name.localizedCaseInsensitiveContains(query)
        }
        
        let sorted = filtered.sorted {
            let lhsPopulation = $0.population ?? 0
            let rhsPopulation = $1.population ?? 0
            if lhsPopulation != rhsPopulation { return lhsPopulation > rhsPopulation }
            return $0.name < $1.name
        }

        let total = sorted.count
        let safeLimit = max(1, limit)
        let start = max(0, min(offset, total))
        let end = max(start, min(start + safeLimit, total))
        let page = (start < end) ? Array(sorted[start..<end]) : []

        return Just((items: page, total: total))
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(200), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }

    func getCityDetails(by id: String) -> AnyPublisher<City, Error> {
        let parts = id.split(separator: ":", maxSplits: 2, omittingEmptySubsequences: false)
        let countryCode = parts.count >= 2 ? String(parts[1]) : ""
        let cityName = parts.count >= 3 ? String(parts[2]) : id

        let region = regionsByCountry[countryCode]?.first(where: { $0.capitalName == cityName })?.name

        let info = coords[cityName] ?? CityInfo(0, 0, nil, nil)
        let city = City(
            id: id,
            name: cityName,
            countryCode: countryCode,
            region: region,
            latitude: info.latitude,
            longitude: info.longitude,
            population: info.population,
            timezone: info.timezone
        )

        return Just(city)
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(200), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }

    func fetchCountries(
        limit: Int,
        offset: Int,
        query: String?,
        sortAsc: Bool
    ) -> AnyPublisher<(items: [Country], total: Int), Error> {
        let filtered = allCountries
            .filter { country in
                guard let query, !query.isEmpty else { return true }
                return country.name.localizedCaseInsensitiveContains(query) ||
                       country.countryCode.localizedCaseInsensitiveContains(query)
            }
            .sorted { sortAsc ? ($0.name < $1.name) : ($0.name > $1.name) }

        let total = filtered.count
        let start = max(0, min(offset, total))
        let end = max(start, min(start + limit, total))
        let page = Array(filtered[start..<end])

        return Just((page, total))
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(250), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }

    // mocking countries
    private let allCountries: [Country] = [
        .init(countryCode: "US", name: "United States", flagEmoji: "🇺🇸"),
        .init(countryCode: "PL", name: "Poland", flagEmoji: "🇵🇱"),
        .init(countryCode: "DE", name: "Germany", flagEmoji: "🇩🇪"),
        .init(countryCode: "FR", name: "France", flagEmoji: "🇫🇷"),
        .init(countryCode: "IT", name: "Italy", flagEmoji: "🇮🇹"),
        .init(countryCode: "ES", name: "Spain", flagEmoji: "🇪🇸"),
        .init(countryCode: "GB", name: "United Kingdom", flagEmoji: "🇬🇧"),
        .init(countryCode: "JP", name: "Japan", flagEmoji: "🇯🇵"),
        .init(countryCode: "CA", name: "Canada", flagEmoji: "🇨🇦"),
        .init(countryCode: "AU", name: "Australia", flagEmoji: "🇦🇺"),
        .init(countryCode: "BR", name: "Brazil", flagEmoji: "🇧🇷"),
        .init(countryCode: "IN", name: "India", flagEmoji: "🇮🇳")
    ]

    // mocking regions by country (country -> regions (with regional capital names))
    private let regionsByCountry: [String: [Region]] = [
        "US": [
            .init(code: "CA", name: "California", countryCode: "US", capitalName: "Sacramento"),
            .init(code: "NY", name: "New York", countryCode: "US", capitalName: "Albany"),
            .init(code: "TX", name: "Texas", countryCode: "US", capitalName: "Austin")
        ],
        "PL": [
            .init(code: "MA", name: "Małopolskie", countryCode: "PL", capitalName: "Kraków"),
            .init(code: "MZ", name: "Mazowieckie", countryCode: "PL", capitalName: "Warsaw"),
            .init(code: "SL", name: "Śląskie", countryCode: "PL", capitalName: "Katowice")
        ],
        "DE": [
            .init(code: "BY", name: "Bavaria", countryCode: "DE", capitalName: "Munich"),
            .init(code: "BE", name: "Berlin", countryCode: "DE", capitalName: "Berlin"),
            .init(code: "NW", name: "North Rhine-Westphalia", countryCode: "DE", capitalName: "Düsseldorf")
        ],
        "FR": [
            .init(code: "IDF", name: "Île-de-France", countryCode: "FR", capitalName: "Paris"),
            .init(code: "PACA", name: "Provence-Alpes-Côte d'Azur", countryCode: "FR", capitalName: "Marseille"),
            .init(code: "ARA", name: "Auvergne-Rhône-Alpes", countryCode: "FR", capitalName: "Lyon")
        ],
        "IT": [
            .init(code: "LAZ", name: "Lazio", countryCode: "IT", capitalName: "Rome"),
            .init(code: "LOM", name: "Lombardy", countryCode: "IT", capitalName: "Milan"),
            .init(code: "CAM", name: "Campania", countryCode: "IT", capitalName: "Naples")
        ],
        "ES": [
            .init(code: "MD", name: "Comunidad de Madrid", countryCode: "ES", capitalName: "Madrid"),
            .init(code: "CT", name: "Catalonia", countryCode: "ES", capitalName: "Barcelona"),
            .init(code: "AN", name: "Andalusia", countryCode: "ES", capitalName: "Seville")
        ],
        "GB": [
            .init(code: "ENG", name: "England", countryCode: "GB", capitalName: "London"),
            .init(code: "SCT", name: "Scotland", countryCode: "GB", capitalName: "Edinburgh"),
            .init(code: "WLS", name: "Wales", countryCode: "GB", capitalName: "Cardiff")
        ],
        "JP": [
            .init(code: "13", name: "Tokyo", countryCode: "JP", capitalName: "Tokyo"),
            .init(code: "27", name: "Osaka", countryCode: "JP", capitalName: "Osaka"),
            .init(code: "01", name: "Hokkaido", countryCode: "JP", capitalName: "Sapporo")
        ],
        "CA": [
            .init(code: "ON", name: "Ontario", countryCode: "CA", capitalName: "Toronto"),
            .init(code: "QC", name: "Quebec", countryCode: "CA", capitalName: "Quebec City"),
            .init(code: "BC", name: "British Columbia", countryCode: "CA", capitalName: "Victoria")
        ],
        "AU": [
            .init(code: "NSW", name: "New South Wales", countryCode: "AU", capitalName: "Sydney"),
            .init(code: "VIC", name: "Victoria", countryCode: "AU", capitalName: "Melbourne"),
            .init(code: "QLD", name: "Queensland", countryCode: "AU", capitalName: "Brisbane")
        ],
        "BR": [
            .init(code: "SP", name: "São Paulo", countryCode: "BR", capitalName: "São Paulo"),
            .init(code: "RJ", name: "Rio de Janeiro", countryCode: "BR", capitalName: "Rio de Janeiro"),
            .init(code: "MG", name: "Minas Gerais", countryCode: "BR", capitalName: "Belo Horizonte")
        ],
        "IN": [
            .init(code: "MH", name: "Maharashtra", countryCode: "IN", capitalName: "Mumbai"),
            .init(code: "DL", name: "Delhi (NCT)", countryCode: "IN", capitalName: "New Delhi"),
            .init(code: "KA", name: "Karnataka", countryCode: "IN", capitalName: "Bengaluru")
        ]
    ]

    private struct CityInfo {
        let latitude: Double
        let longitude: Double
        let population: Int?
        let timezone: String?

        init(_ latitude: Double, _ longitude: Double, _ population: Int?, _ timezone: String?) {
            self.latitude = latitude
            self.longitude = longitude
            self.population = population
            self.timezone = timezone
        }
    }

    // mocked city data by name
    private let coords: [String: CityInfo] = [
        "Sacramento": .init(38.575764, -121.478851, 525000, "America/Los_Angeles"),
        "Albany": .init(42.6526, -73.7562, 100000, "America/New_York"),
        "Austin": .init(30.2672, -97.7431, 965000, "America/Chicago"),
        "Kraków": .init(50.0647, 19.9450, 800000, "Europe/Warsaw"),
        "Warsaw": .init(52.2297, 21.0122, 1790000, "Europe/Warsaw"),
        "Katowice": .init(50.2649, 19.0238, 290000, "Europe/Warsaw"),
        "Munich": .init(48.1351, 11.5820, 1480000, "Europe/Berlin"),
        "Berlin": .init(52.5200, 13.4050, 3700000, "Europe/Berlin"),
        "Düsseldorf": .init(51.2277, 6.7735, 640000, "Europe/Berlin"),
        "Paris": .init(48.8566, 2.3522, 2140000, "Europe/Paris"),
        "Marseille": .init(43.2965, 5.3698, 861000, "Europe/Paris"),
        "Lyon": .init(45.7640, 4.8357, 522000, "Europe/Paris"),
        "Rome": .init(41.9028, 12.4964, 2870000, "Europe/Rome"),
        "Milan": .init(45.4642, 9.1900, 1370000, "Europe/Rome"),
        "Naples": .init(40.8518, 14.2681, 960000, "Europe/Rome"),
        "Madrid": .init(40.4168, -3.7038, 3220000, "Europe/Madrid"),
        "Barcelona": .init(41.3851, 2.1734, 1620000, "Europe/Madrid"),
        "Seville": .init(37.3891, -5.9845, 684000, "Europe/Madrid"),
        "London": .init(51.5074, -0.1278, 8980000, "Europe/London"),
        "Edinburgh": .init(55.9533, -3.1883, 548000, "Europe/London"),
        "Cardiff": .init(51.4816, -3.1791, 366000, "Europe/London"),
        "Tokyo": .init(35.6762, 139.6503, 13960000, "Asia/Tokyo"),
        "Osaka": .init(34.6937, 135.5023, 2700000, "Asia/Tokyo"),
        "Sapporo": .init(43.0618, 141.3545, 1950000, "Asia/Tokyo"),
        "Toronto": .init(43.6532, -79.3832, 2930000, "America/Toronto"),
        "Quebec City": .init(46.8139, -71.2080, 549000, "America/Toronto"),
        "Victoria": .init(48.4284, -123.3656, 92000, "America/Vancouver"),
        "Sydney": .init( -33.8688, 151.2093, 5312000, "Australia/Sydney"),
        "Melbourne": .init(-37.8136, 144.9631, 5078000, "Australia/Melbourne"),
        "Brisbane": .init(-27.4698, 153.0251, 2560000, "Australia/Brisbane"),
        "São Paulo": .init(-23.5505, -46.6333, 12300000, "America/Sao_Paulo"),
        "Rio de Janeiro": .init(-22.9068, -43.1729, 6748000, "America/Sao_Paulo"),
        "Belo Horizonte": .init(-19.9167, -43.9345, 2510000, "America/Sao_Paulo"),
        "Mumbai": .init(19.0760, 72.8777, 12400000, "Asia/Kolkata"),
        "New Delhi": .init(28.6139, 77.2090, 16787941, "Asia/Kolkata"),
        "Bengaluru": .init(12.9716, 77.5946, 8420000, "Asia/Kolkata")
    ]
}
