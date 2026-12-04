import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {
    
    @Published private(set) var items: [FavoriteCity] = []
    private let repo: FavoritesRepository

    init(repo: FavoritesRepository) {
        self.repo = repo
        repo.itemsPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: &$items)
    }

    func remove(at offsets: IndexSet) {
        repo.remove(at: offsets)
    }
}
