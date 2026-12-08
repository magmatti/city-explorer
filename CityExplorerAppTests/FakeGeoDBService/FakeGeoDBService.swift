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
        let filtered = countries.filter { c in
            guard let q = query, !q.isEmpty else { return true }
            return c.name.localizedCaseInsensitiveContains(q) ||
                   c.countryCode.localizedCaseInsensitiveContains(q)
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
        let filtered = cities.filter { $0.countryCode == countryCode }.filter { c in
            guard let q = query, !q.isEmpty else { return true }
            return c.name.localizedCaseInsensitiveContains(q)
        }
        let sorted = filtered.sorted {
            let lp = $0.population ?? 0, rp = $1.population ?? 0
            if lp != rp { return lp > rp }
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
