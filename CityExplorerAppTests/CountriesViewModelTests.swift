import XCTest
@testable import CityExplorerApp

@MainActor
final class CountriesViewModelTests: XCTestCase {

    var service: FakeGeoDBService!
    var viewModel: CountriesViewModel!

    override func setUp() {
        super.setUp()
        service = FakeGeoDBService()
        
        service.countries = [
            Country(countryCode: "PL", name: "Poland", flagEmoji: "🇵🇱"),
            Country(countryCode: "DE", name: "Germany", flagEmoji: "🇩🇪"),
            Country(countryCode: "FR", name: "France", flagEmoji: "🇫🇷"),
            Country(countryCode: "IT", name: "Italy", flagEmoji: "🇮🇹"),
            Country(countryCode: "ES", name: "Spain", flagEmoji: "🇪🇸"),
            Country(countryCode: "GB", name: "United Kingdom", flagEmoji: "🇬🇧"),
            Country(countryCode: "JP", name: "Japan", flagEmoji: "🇯🇵"),
            Country(countryCode: "CA", name: "Canada", flagEmoji: "🇨🇦"),
            Country(countryCode: "AU", name: "Australia", flagEmoji: "🇦🇺"),
            Country(countryCode: "BR", name: "Brazil", flagEmoji: "🇧🇷"),
            Country(countryCode: "US", name: "United States", flagEmoji: "🇺🇸"),
            Country(countryCode: "IN", name: "India", flagEmoji: "🇮🇳")
        ]
        
        viewModel = CountriesViewModel(api: service)
    }

    private func awaitNextItemsUpdate(_ action: () -> Void, file: StaticString = #file, line: UInt = #line) {
        let exp = expectation(description: "items updated")
        var token: Any?
        token = viewModel.$items.dropFirst().first().sink { _ in
            exp.fulfill()
            _ = token
        }
        action()
        wait(for: [exp], timeout: 2.0)
    }

    func testInitialLoadAscending() {
        viewModel.limit = 5
        viewModel.sortAsc = true
        awaitNextItemsUpdate { viewModel.reload() }

        XCTAssertEqual(viewModel.items.map(\.name), ["Australia", "Brazil", "Canada", "France", "Germany"])
        XCTAssertEqual(viewModel.total, 12)
    }

    func testPaginationNextPrev() {
        viewModel.limit = 4
        viewModel.sortAsc = true
        awaitNextItemsUpdate { viewModel.reload() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Australia", "Brazil", "Canada", "France"])

        awaitNextItemsUpdate { viewModel.nextPage() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Germany", "India", "Italy", "Japan"])

        awaitNextItemsUpdate { viewModel.prevPage() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Australia", "Brazil", "Canada", "France"])
    }

    func testSearchByNameOrCode() {
        viewModel.limit = 10
        viewModel.sortAsc = true
        viewModel.query = "pol"
        awaitNextItemsUpdate { viewModel.reload() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Poland"])
        XCTAssertEqual(viewModel.total, 1)

        viewModel.query = "JP"
        awaitNextItemsUpdate { viewModel.reload() }
        XCTAssertEqual(viewModel.items.map(\.name), ["Japan"])
        XCTAssertEqual(viewModel.total, 1)
    }

    private func awaitLoadFailed(_ action: () -> Void) {
        let exp = expectation(description: "load failed")
        var token: Any?
        token = viewModel.$loadFailed.dropFirst().first(where: { $0 }).sink { _ in
            exp.fulfill()
            _ = token
        }
        action()
        wait(for: [exp], timeout: 2.0)
    }

    func testFailedPageKeepsCurrentPage() {
        viewModel.limit = 4
        viewModel.sortAsc = true
        awaitNextItemsUpdate { viewModel.reload() }

        service.shouldFail = true
        awaitLoadFailed { viewModel.nextPage() }

        XCTAssertEqual(viewModel.items.map(\.name), ["Australia", "Brazil", "Canada", "France"])
        XCTAssertEqual(viewModel.offset, 0)
        XCTAssertEqual(viewModel.total, 12)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testRetryLoadsFailedPageAndClearsError() {
        viewModel.limit = 4
        viewModel.sortAsc = true
        awaitNextItemsUpdate { viewModel.reload() }

        service.shouldFail = true
        awaitLoadFailed { viewModel.nextPage() }

        service.shouldFail = false
        awaitNextItemsUpdate { viewModel.retry() }

        XCTAssertEqual(viewModel.items.map(\.name), ["Germany", "India", "Italy", "Japan"])
        XCTAssertEqual(viewModel.offset, 4)
        XCTAssertFalse(viewModel.loadFailed)
    }

    func testSortDescending() {
        viewModel.limit = 5
        viewModel.sortAsc = false
        awaitNextItemsUpdate { viewModel.reload() }

        XCTAssertEqual(viewModel.items.map(\.name), ["United States", "United Kingdom", "Spain", "Poland", "Japan"])
    }
}
