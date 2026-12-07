import Foundation
import Combine

final class CountriesViewModel: ObservableObject {
    
    @Published var items: [Country] = []
    @Published var isLoading = false
    @Published var query = ""
    @Published var sortAsc = true
    @Published var total = 0
    @Published var limit = 10
    @Published var offset = 0
    
    private let api: GeoDBService
    private var bag = Set<AnyCancellable>()
    private var currentLoad: AnyCancellable?
    private let pageChanges = PassthroughSubject<Void, Never>()
    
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
        currentLoad = api.fetchCountries(
            limit: limit,
            offset: offset,
            query: query,
            sortAsc: sortAsc
        )
        .sink { [weak self] result in
            self?.items = result.items
            self?.total = result.total
            self?.isLoading = false
        }
    }
    
    func nextPage() {
        guard offset + limit < total else { return }
        offset += limit
        isLoading = true
        pageChanges.send()
    }
    
    func prevPage() {
        offset = max(0, offset - limit)
        isLoading = true
        pageChanges.send()
    }
}
