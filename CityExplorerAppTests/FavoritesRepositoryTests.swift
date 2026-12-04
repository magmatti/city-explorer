import Foundation
import XCTest
@testable import CityExplorerApp

@MainActor
final class FavoritesRepositoryTests: XCTestCase {
    
    var defaults: UserDefaults!
    var repo: FavoritesRepositoryImpl!
    var suiteName: String!
    
    override func setUp() {
        super.setUp()
        
        suiteName = "FavoritesTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        repo = FavoritesRepositoryImpl(defaults: defaults)
    }
    
    override func tearDown() {
        repo = nil
        if let suiteName = suiteName {
            defaults.removePersistentDomain(forName: suiteName)
        }
        defaults = nil
        suiteName = nil
        super.tearDown()
    }
    
    func testToggleAddAndRemove() {
        let fav = FavoriteCity(
            id: "mock:PL:Warsaw",
            name: "Warsaw",
            countryCode: "PL",
            regionCode: "",
            regionName: ""
        )

        XCTAssertFalse(repo.isFavorite(id: fav.id))

        repo.toggle(fav)
        XCTAssertTrue(repo.isFavorite(id: fav.id))
        XCTAssertEqual(repo.items.count, 1)

        repo.toggle(fav)
        XCTAssertFalse(repo.isFavorite(id: fav.id))
        XCTAssertEqual(repo.items.count, 0)
    }

    func testMergeDetailsUpdatesExistingFavorite() {
        let fav = FavoriteCity(
            id: "mock:PL:Warsaw",
            name: "Warsaw",
            countryCode: "PL",
            regionCode: "",
            regionName: ""
        )
        repo.toggle(fav)
        XCTAssertNotNil(repo.items.first)

        repo.mergeDetails(
            id: fav.id,
            latitude: 52.2297,
            longitude: 21.0122,
            population: 1790000,
            timezone: "Europe/Warsaw"
        )

        let updated = repo.items.first(where: { $0.id == fav.id })!
        XCTAssertEqual(updated.latitude!, 52.2297, accuracy: 0.0001)
        XCTAssertEqual(updated.longitude!, 21.0122, accuracy: 0.0001)
        XCTAssertEqual(updated.population, 1790000)
        XCTAssertEqual(updated.timezone, "Europe/Warsaw")
    }

    func testPersistenceRoundTrip() {
        let fav = FavoriteCity(
            id: "mock:PL:Warsaw",
            name: "Warsaw",
            countryCode: "PL",
            regionCode: "",
            regionName: ""
        )
        
        repo.toggle(fav)

        let again = FavoritesRepositoryImpl(defaults: defaults)
        XCTAssertTrue(again.isFavorite(id: fav.id))
        XCTAssertEqual(again.items.count, 1)
    }
}
