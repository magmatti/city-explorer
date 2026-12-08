import XCTest
@testable import CityExplorerApp

final class CountriesViewModelTests: XCTestCase {

    var service: FakeGeoDBService!
    var vm: CountriesViewModel!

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
            Country(countryCode: "IN", name: "India", flagEmoji: "🇮🇳"),
        ]
        
        vm = CountriesViewModel(api: service)
    }

    private func awaitNextItemsUpdate(_ action: () -> Void, file: StaticString = #file, line: UInt = #line) {
        let exp = expectation(description: "items updated")
        var token: Any?
        token = vm.$items.dropFirst().first().sink { _ in
            exp.fulfill()
            _ = token
        }
        action()
        wait(for: [exp], timeout: 2.0)
    }

    func testInitialLoadAscending() {
        vm.limit = 5
        vm.sortAsc = true
        awaitNextItemsUpdate { vm.reload() }

        XCTAssertEqual(vm.items.map(\.name), ["Australia", "Brazil", "Canada", "France", "Germany"])
        XCTAssertEqual(vm.total, 12)
    }

    func testPaginationNextPrev() {
        vm.limit = 4
        vm.sortAsc = true
        awaitNextItemsUpdate { vm.reload() }
        XCTAssertEqual(vm.items.map(\.name), ["Australia", "Brazil", "Canada", "France"])

        awaitNextItemsUpdate { vm.nextPage() }
        XCTAssertEqual(vm.items.map(\.name), ["Germany", "India", "Italy", "Japan"])

        awaitNextItemsUpdate { vm.prevPage() }
        XCTAssertEqual(vm.items.map(\.name), ["Australia", "Brazil", "Canada", "France"])
    }

    func testSearchByNameOrCode() {
        vm.limit = 10
        vm.sortAsc = true
        vm.query = "pol"
        awaitNextItemsUpdate { vm.reload() }
        XCTAssertEqual(vm.items.map(\.name), ["Poland"])
        XCTAssertEqual(vm.total, 1)

        vm.query = "JP"
        awaitNextItemsUpdate { vm.reload() }
        XCTAssertEqual(vm.items.map(\.name), ["Japan"])
        XCTAssertEqual(vm.total, 1)
    }

    private func awaitLoadFailed(_ action: () -> Void) {
        let exp = expectation(description: "load failed")
        var token: Any?
        token = vm.$loadFailed.dropFirst().first(where: { $0 }).sink { _ in
            exp.fulfill()
            _ = token
        }
        action()
        wait(for: [exp], timeout: 2.0)
    }

    func testFailedPageKeepsCurrentPage() {
        vm.limit = 4
        vm.sortAsc = true
        awaitNextItemsUpdate { vm.reload() }

        service.shouldFail = true
        awaitLoadFailed { vm.nextPage() }

        XCTAssertEqual(vm.items.map(\.name), ["Australia", "Brazil", "Canada", "France"])
        XCTAssertEqual(vm.offset, 0)
        XCTAssertEqual(vm.total, 12)
        XCTAssertFalse(vm.isLoading)
    }

    func testRetryLoadsFailedPageAndClearsError() {
        vm.limit = 4
        vm.sortAsc = true
        awaitNextItemsUpdate { vm.reload() }

        service.shouldFail = true
        awaitLoadFailed { vm.nextPage() }

        service.shouldFail = false
        awaitNextItemsUpdate { vm.retry() }

        XCTAssertEqual(vm.items.map(\.name), ["Germany", "India", "Italy", "Japan"])
        XCTAssertEqual(vm.offset, 4)
        XCTAssertFalse(vm.loadFailed)
    }

    func testSortDescending() {
        vm.limit = 5
        vm.sortAsc = false
        awaitNextItemsUpdate { vm.reload() }

        XCTAssertEqual(vm.items.map(\.name), ["United States", "United Kingdom", "Spain", "Poland", "Japan"])
    }
}
