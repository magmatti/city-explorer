import Foundation
import Combine
@testable import CityExplorerApp

final class FakeGeoDBService: GeoDBService {

    var countries: [Country] = []
    var cities: [City] = []
    var cityDetails: [String: City] = [:]
    var shouldFail = false

    struct FakeError: Error {}

    private func respond<T>(_ value: T) -> AnyPublisher<T, Error> {
        if shouldFail {
            return Fail(error: FakeError()).eraseToAnyPublisher()
        }
        return Just(value).setFailureType(to: Error.self).eraseToAnyPublisher()
    }

    func fetchCountries(
        limit: Int, offset: Int, query: String?, sortAsc: Bool
    ) -> AnyPublisher<(items: [Country], total: Int), Error> {
        let filtered = countries.filter { country in
            guard let query, !query.isEmpty else { return true }
            return country.name.localizedCaseInsensitiveContains(query) ||
                   country.countryCode.localizedCaseInsensitiveContains(query)
        }
        let sorted = filtered.sorted { sortAsc ? ($0.name < $1.name) : ($0.name > $1.name) }
        let start = max(0, min(offset, sorted.count))
        let end = max(start, min(start + max(1, limit), sorted.count))
        let page = Array(sorted[start..<end])
        return respond((items: page, total: sorted.count))
    }

    func fetchCountryCities(
        countryCode: String, limit: Int, offset: Int, query: String?
    ) -> AnyPublisher<(items: [City], total: Int), Error> {
        let filtered = cities.filter { $0.countryCode == countryCode }.filter { city in
            guard let query, !query.isEmpty else { return true }
            return city.name.localizedCaseInsensitiveContains(query)
        }
        let sorted = filtered.sorted {
            let lhsPopulation = $0.population ?? 0, rhsPopulation = $1.population ?? 0
            if lhsPopulation != rhsPopulation { return lhsPopulation > rhsPopulation }
            return $0.name < $1.name
        }
        let start = max(0, min(offset, sorted.count))
        let end = max(start, min(start + max(1, limit), sorted.count))
        let page = Array(sorted[start..<end])
        return respond((items: page, total: sorted.count))
    }

    func getCityDetails(by id: String) -> AnyPublisher<City, Error> {
        guard let city = cityDetails[id] else {
            return Fail(error: FakeError()).eraseToAnyPublisher()
        }
        return respond(city)
    }
}
