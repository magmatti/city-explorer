import SwiftUI

struct FavoritesView: View {

    @StateObject private var viewModel: FavoritesViewModel
    private let api: GeoDBService
    private let repo: FavoritesRepository
    
    init(api: GeoDBService, repo: FavoritesRepository) {
        self.api = api
        self.repo = repo
        _viewModel = StateObject(wrappedValue: FavoritesViewModel(repo: repo))
    }

    var body: some View {
        VStack(spacing: 12) {
            GradientHeader(
                title: LocalizedStringKey("Favorites"),
                subtitle: LocalizedStringKey("Your saved cities")
            )
            .padding()

            List {
                if viewModel.items.isEmpty {
                    Section {
                        VStack(spacing: 8) {
                            Text("No favorites yet").font(.headline)
                            Text("Tap the heart on a city or swipe a row in the list.")
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 12)
                    }
                } else {
                    ForEach(viewModel.items.sorted(by: { $0.addedAt > $1.addedAt })) { favorite in

                        NavigationLink {
                            CityDetailView(
                                cityId: favorite.id,
                                displayName: favorite.name,
                                countryCode: favorite.countryCode,
                                region: favorite.region,
                                api: api,
                                repo: repo
                            )
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(favorite.name).font(.headline)
                                if let region = favorite.region {
                                    Text("\(region), \(favorite.countryCode)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                } else {
                                    Text(favorite.countryCode)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                        .listRowInsets(.init(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .swipeActions {
                            Button(role: .destructive) {
                                if let idx = viewModel.items.firstIndex(of: favorite) {
                                    viewModel.remove(at: IndexSet(integer: idx))
                                }
                            } label: { Label("Remove", systemImage: "trash") }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .padding(.horizontal)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    FavoritesView(
        api: MockGeoDBService(),
        repo: FavoritesRepoPreviewMock()
    )
}
