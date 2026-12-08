import XCTest
@testable import CityExplorerApp

@MainActor
final class CitiesViewModelTests: XCTestCase {

    var service: FakeGeoDBService!
    var viewModel: CitiesViewModel!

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
        viewModel = CitiesViewModel(country: country, api: service, repo: FavoritesRepoPreviewMock())
    }

    private func awaitNextItemsUpdate(_ action: () -> Void) {
        let exp = expectation(description: "items updated")
        var token: Any?
        token = viewModel.$items.dropFirst().first().sink { _ in
            exp.fulfill()
            _ = token
        }
        action()
        wait(for: [exp], timeout: 2.0)
    }

    func testInitialLoadLoadsFirstPage() {
        viewModel.limit = 2
        awaitNextItemsUpdate { viewModel.reload() }
        XCTAssertEqual(viewModel.items.count, 2)
        XCTAssertEqual(viewModel.total, 4)
        XCTAssertEqual(viewModel.items.first?.name, "Warsaw")
    }

    func testPaginationNextPrev() {
        viewModel.limit = 2
        awaitNextItemsUpdate { viewModel.reload() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Warsaw", "Kraków"])

        awaitNextItemsUpdate { viewModel.nextPage() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Gdańsk", "Lublin"])

        awaitNextItemsUpdate { viewModel.prevPage() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Warsaw", "Kraków"])
    }

    func testSearchFilters() {
        viewModel.limit = 10
        viewModel.query = "kra"
        awaitNextItemsUpdate { viewModel.reload() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Kraków"])
        XCTAssertEqual(viewModel.total, 1)
    }

    func testFailedPageKeepsCurrentPage() {
        viewModel.limit = 2
        awaitNextItemsUpdate { viewModel.reload() }

        service.shouldFail = true
        let exp = expectation(description: "load failed")
        var token: Any?
        token = viewModel.$loadFailed.dropFirst().first(where: { $0 }).sink { _ in
            exp.fulfill()
            _ = token
        }
        viewModel.nextPage()
        wait(for: [exp], timeout: 2.0)

        XCTAssertEqual(viewModel.items.map(\.name), ["Warsaw", "Kraków"])
        XCTAssertEqual(viewModel.offset, 0)
        XCTAssertFalse(viewModel.isLoading)
    }
}
