import Foundation
import Combine

@MainActor
final class FavoritesRepoPreviewMock: FavoritesRepository {
    
    @Published private var storage: [FavoriteCity]
    
    init(items: [FavoriteCity] = []) {
        storage = items
    }
    
    var items: [FavoriteCity] { storage }
    
    var itemsPublisher: AnyPublisher<[FavoriteCity], Never> { $storage.eraseToAnyPublisher() }

    func isFavorite(id: String) -> Bool {
        storage.contains { $0.id == id }
    }
    
    func toggle(_ favorite: FavoriteCity) {
        if let i = storage.firstIndex(where: { $0.id == favorite.id }) {
            storage.remove(at: i)
        } else {
            storage.append(favorite)
        }
    }
    
    func remove(at offsets: IndexSet) {
        storage.remove(atOffsets: offsets)
    }
    
    func mergeDetails(id: String, latitude: Double?, longitude: Double?, population: Int?, timezone: String?) {}
}
