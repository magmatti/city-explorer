import XCTest
import Combine
@testable import CityExplorerApp

@MainActor
final class CityDetailsViewModelTests: XCTestCase {

    var service: FakeGeoDBService!
    var viewModel: CityDetailsViewModel!
    var bag = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        service = FakeGeoDBService()
        service.cityDetails["mock:PL:Warsaw"] = City(
            id: "mock:PL:Warsaw",
            name: "Warsaw",
            countryCode: "PL",
            region: "Masovian Voivodeship",
            latitude: 52.2297,
            longitude: 21.0122,
            population: 1790000,
            timezone: "Europe/Warsaw"
        )
        viewModel = CityDetailsViewModel(cityId: "mock:PL:Warsaw", api: service, repo: FavoritesRepoPreviewMock())
    }

    override func tearDown() {
        bag.removeAll()
        viewModel = nil
        service = nil
        super.tearDown()
    }

    func testLoadsCityDetails() {
        let exp = expectation(description: "details loaded")
        viewModel.$isLoading.dropFirst().sink { loading in
            if !loading { exp.fulfill() }
        }.store(in: &bag)

        viewModel.load()
        wait(for: [exp], timeout: 1.0)

        XCTAssertEqual(viewModel.city?.name, "Warsaw")
        XCTAssertEqual(viewModel.city?.population, 1790000)
        XCTAssertEqual(viewModel.city?.timezone, "Europe/Warsaw")
        XCTAssertEqual(viewModel.city?.latitude ?? 0, 52.2297, accuracy: 0.0001)
    }

    func testFailedLoadLeavesCityEmpty() {
        service.shouldFail = true
        let failing = CityDetailsViewModel(cityId: "mock:PL:Warsaw", api: service, repo: FavoritesRepoPreviewMock())

        XCTAssertNil(failing.city)
        XCTAssertTrue(failing.loadFailed)
        XCTAssertFalse(failing.isLoading)
    }
}
