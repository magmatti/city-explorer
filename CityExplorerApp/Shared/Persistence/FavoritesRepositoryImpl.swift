import Foundation
import Combine

@MainActor
final class FavoritesRepositoryImpl: FavoritesRepository {
    
    @Published private var storage: [FavoriteCity] = []
    var items: [FavoriteCity] { storage }
    var itemsPublisher: AnyPublisher<[FavoriteCity], Never> { $storage.eraseToAnyPublisher() }
    
    private let defaults: UserDefaults
    private let key = "favorites.v1"
    
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode([FavoriteCity].self, from: data) {
            storage = decoded
        }
    }
    
    func isFavorite(id: String) -> Bool {
        storage.contains { $0.id == id }
    }
    
    func toggle(_ favorite: FavoriteCity) {
        if let i = storage.firstIndex(where: { $0.id == favorite.id }) {
            storage.remove(at: i)
        } else {
            storage.append(favorite)
        }
        persist()
    }
    
    func remove(at offsets: IndexSet) {
        storage.remove(atOffsets: offsets)
        persist()
    }
    
    func mergeDetails(
        id: String,
        latitude: Double?, longitude: Double?,
        population: Int?, timezone: String?
    ) {
        guard let i = storage.firstIndex(where: { $0.id == id }) else { return }
        var favorite = storage[i]
        favorite.latitude = latitude ?? favorite.latitude
        favorite.longitude = longitude ?? favorite.longitude
        favorite.population = population ?? favorite.population
        favorite.timezone = timezone ?? favorite.timezone
        storage[i] = favorite
        persist()
    }
    
    private func persist() {
        if let data = try? JSONEncoder().encode(storage) {
            defaults.set(data, forKey: key)
        }
    }
}
