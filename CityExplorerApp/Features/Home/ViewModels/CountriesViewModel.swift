import Foundation
import Combine

@MainActor
final class CountriesViewModel: ObservableObject {
    
    @Published var items: [Country] = []
    @Published var isLoading = false
    @Published var query = ""
    @Published var sortAsc = true
    @Published var total = 0
    @Published var limit = 10
    @Published var offset = 0
    @Published var loadFailed = false
    
    private let api: GeoDBService
    private var bag = Set<AnyCancellable>()
    private var currentLoad: AnyCancellable?
    private let pageChanges = PassthroughSubject<Void, Never>()
    private var shownOffset = 0
    private var failedOffset: Int?
    
    init(api: GeoDBService) {
        self.api = api
        
        pageChanges
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .sink { [weak self] in self?.reload() }
            .store(in: &bag)
        
        reload()
    }
    
    func reload() {
        isLoading = true
        loadFailed = false
        let requestedOffset = offset
        currentLoad = api.fetchCountries(
            limit: limit,
            offset: offset,
            query: query,
            sortAsc: sortAsc
        )
        .sink { [weak self] completion in
            guard let self, case .failure = completion else { return }
            self.failedOffset = requestedOffset
            self.offset = self.shownOffset
            self.loadFailed = true
            self.isLoading = false
        } receiveValue: { [weak self] result in
            guard let self else { return }
            self.items = result.items
            self.total = result.total
            self.shownOffset = requestedOffset
            self.failedOffset = nil
            self.isLoading = false
        }
    }
    
    func retry() {
        if let failedOffset { offset = failedOffset }
        reload()
    }
    
    func nextPage() {
        guard offset + limit < total else { return }
        offset += limit
        currentLoad = nil
        isLoading = true
        pageChanges.send()
    }
    
    func prevPage() {
        offset = max(0, offset - limit)
        currentLoad = nil
        isLoading = true
        pageChanges.send()
    }
}
