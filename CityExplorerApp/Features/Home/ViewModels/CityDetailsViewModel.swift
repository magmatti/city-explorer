import Combine

@MainActor
final class CityDetailsViewModel: ObservableObject {
    
    @Published var city: City?
    @Published var isLoading = false
    @Published var loadFailed = false
    @Published private(set) var favoriteIds: Set<String> = []
    
    private let api: GeoDBService
    private let cityId: String
    private var bag = Set<AnyCancellable>()
    private var currentLoad: AnyCancellable?
    
    private let repo: FavoritesRepository

    init(cityId: String, api: GeoDBService, repo: FavoritesRepository) {
        self.cityId = cityId
        self.api = api
        self.repo = repo
        
        repo.itemsPublisher
            .map { Set($0.map(\.id)) }
            .sink { [weak self] ids in
                self?.favoriteIds = ids
            }
            .store(in: &bag)
        
        load()
    }

    func load() {
        isLoading = true
        loadFailed = false
        currentLoad = api.getCityDetails(by: cityId)
            .sink { [weak self] completion in
                guard let self, case .failure = completion else { return }
                self.loadFailed = true
                self.isLoading = false
            } receiveValue: { [weak self] city in
                self?.city = city
                self?.isLoading = false
            }
    }
    
    func isFavorite(_ id: String) -> Bool {
        favoriteIds.contains(id)
    }
    
    func toggleFavorite(_ favorite: FavoriteCity) {
        repo.toggle(favorite)
    }
    
   func mergeFavoriteDetails(
       id: String,
       latitude: Double?, longitude: Double?,
       population: Int?, timezone: String?
   ) {
       repo.mergeDetails(
           id: id,
           latitude: latitude, longitude: longitude,
           population: population, timezone: timezone
       )
   }
}
