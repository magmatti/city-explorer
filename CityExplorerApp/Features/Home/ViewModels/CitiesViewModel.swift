import Foundation
import Combine

@MainActor
final class CitiesViewModel: ObservableObject {
    
    @Published var items: [City] = []
    @Published var isLoading = false
    @Published var query = ""
    @Published var total = 0
    @Published var limit = 10
    @Published var offset = 0
    @Published private(set) var favoriteIds: Set<String> = []

    let country: Country
    private let api: GeoDBService
    private var bag = Set<AnyCancellable>()
    private var currentLoad: AnyCancellable?
    private let pageChanges = PassthroughSubject<Void, Never>()
    
    private let repo: FavoritesRepository

    init(country: Country, api: GeoDBService, repo: FavoritesRepository) {
        self.country = country
        self.api = api
        self.repo = repo
        
        repo.itemsPublisher
            .map { Set($0.map(\.id)) }
            .sink { [weak self] ids in
                self?.favoriteIds = ids
            }
            .store(in: &bag)
        
        pageChanges
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .sink { [weak self] in self?.reload() }
            .store(in: &bag)
        
        reload()
    }

    func reload() {
        isLoading = true
        currentLoad = api.fetchCountryCities(
            countryCode: country.countryCode,
            limit: limit,
            offset: offset,
            query: query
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
    
    func isFavorite(id: String) -> Bool {
        favoriteIds.contains(id)
    }
    
    func toggle(_ f: FavoriteCity) {
        repo.toggle(f)
    }
    
    var favoritesRepo: FavoritesRepository { repo }
}
