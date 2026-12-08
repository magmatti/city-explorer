import XCTest
@testable import CityExplorerApp

@MainActor
final class CitiesViewModelTests: XCTestCase {

    var service: FakeGeoDBService!
    var vm: CitiesViewModel!

    override func setUp() {
        super.setUp()
        service = FakeGeoDBService()
        
        service.cities = [
            City(
                id: "1",
                name: "Warsaw",
                countryCode: "PL",
                region: "Masovian Voivodeship",
                latitude: 0,
                longitude: 0,
                population: 1_790_000,
                timezone: "Europe/Warsaw"
            ),
            City(
                id: "2",
                name: "Kraków",
                countryCode: "PL",
                region: "Lesser Poland Voivodeship",
                latitude: 0,
                longitude: 0,
                population: 800_000,
                timezone: "Europe/Warsaw"
            ),
            City(
                id: "3",
                name: "Gdańsk",
                countryCode: "PL",
                region: "Pomeranian Voivodeship",
                latitude: 0,
                longitude: 0,
                population: 486_000,
                timezone: "Europe/Warsaw"
            ),
            City(
                id: "4",
                name: "Lublin",
                countryCode: "PL",
                region: "Lublin Voivodeship",
                latitude: 0,
                longitude: 0,
                population: 338_000,
                timezone: "Europe/Warsaw"
            )
        ]
        
        let country = Country(countryCode: "PL", name: "Poland", flagEmoji: "🇵🇱")
        vm = CitiesViewModel(country: country, api: service, repo: FavoritesRepoPreviewMock())
    }

    private func awaitNextItemsUpdate(_ action: () -> Void) {
        let exp = expectation(description: "items updated")
        var token: Any?
        token = vm.$items.dropFirst().first().sink { _ in
            exp.fulfill()
            _ = token
        }
        action()
        wait(for: [exp], timeout: 2.0)
    }

    func testInitialLoadLoadsFirstPage() {
        vm.limit = 2
        awaitNextItemsUpdate { vm.reload() }
        XCTAssertEqual(vm.items.count, 2)
        XCTAssertEqual(vm.total, 4)
        XCTAssertEqual(vm.items.first?.name, "Warsaw")
    }

    func testPaginationNextPrev() {
        vm.limit = 2
        awaitNextItemsUpdate { vm.reload() }
        XCTAssertEqual(vm.items.map(\.name), ["Warsaw", "Kraków"])

        awaitNextItemsUpdate { vm.nextPage() }
        XCTAssertEqual(vm.items.map(\.name), ["Gdańsk", "Lublin"])

        awaitNextItemsUpdate { vm.prevPage() }
        XCTAssertEqual(vm.items.map(\.name), ["Warsaw", "Kraków"])
    }

    func testSearchFilters() {
        vm.limit = 10
        vm.query = "kra"
        awaitNextItemsUpdate { vm.reload() }
        XCTAssertEqual(vm.items.map(\.name), ["Kraków"])
        XCTAssertEqual(vm.total, 1)
    }

    func testFailedPageKeepsCurrentPage() {
        vm.limit = 2
        awaitNextItemsUpdate { vm.reload() }

        service.shouldFail = true
        let exp = expectation(description: "load failed")
        var token: Any?
        token = vm.$loadFailed.dropFirst().first(where: { $0 }).sink { _ in
            exp.fulfill()
            _ = token
        }
        vm.nextPage()
        wait(for: [exp], timeout: 2.0)

        XCTAssertEqual(vm.items.map(\.name), ["Warsaw", "Kraków"])
        XCTAssertEqual(vm.offset, 0)
        XCTAssertFalse(vm.isLoading)
    }
}
