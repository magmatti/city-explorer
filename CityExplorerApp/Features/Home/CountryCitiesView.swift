import SwiftUI

struct CountryCitiesView: View {
    
    @StateObject var viewModel: CitiesViewModel
    
    private let api: GeoDBService

    init(country: Country, api: GeoDBService, repo: FavoritesRepository) {
        self.api = api
        _viewModel = StateObject(wrappedValue: CitiesViewModel(country: country, api: api, repo: repo))
    }

    var body: some View {
        VStack(spacing: 12) {
            GradientHeader(title: viewModel.country.name, subtitle: viewModel.country.countryCode)
                .padding(.horizontal)

            HStack {
                TextField("Search city…", text: $viewModel.query)
                    .textFieldStyle(.roundedBorder)
                Button("Search") { viewModel.offset = 0; viewModel.reload() }
            }
            .padding(.horizontal)

            if viewModel.isLoading { ProgressView("Loading…").padding() }
            
            if viewModel.loadFailed { LoadErrorView { viewModel.retry() } }

            List {
                ForEach(viewModel.items) { city in
                    let fav = FavoriteCity(
                        id: city.id,
                        name: city.name,
                        countryCode: viewModel.country.countryCode,
                        region: city.region
                    )

                    HStack {
                        NavigationLink {
                            CityDetailView(
                                cityId: city.id,
                                displayName: city.name,
                                countryCode: viewModel.country.countryCode,
                                region: city.region,
                                api: api,
                                repo: viewModel.favoritesRepo
                            )
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(city.name).font(.headline)
                                Text(city.region ?? viewModel.country.countryCode)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }

                        Spacer(minLength: 12)

                        Button { viewModel.toggle(fav) } label: {
                            Image(systemName: viewModel.isFavorite(id: fav.id) ? "heart.fill" : "heart")
                                .foregroundStyle(.pink.opacity(0.95))
                                .font(.title3)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 6)
                    .swipeActions {
                        Button { viewModel.toggle(fav) } label: {
                            Label(viewModel.isFavorite(id: fav.id) ? "Unfavorite" : "Favorite",
                                  systemImage: viewModel.isFavorite(id: fav.id) ? "heart.slash" : "heart.fill")
                        }
                        .tint(.pink)
                    }
                }
            }
            .listStyle(.plain)

            HStack {
                Button("Prev") { viewModel.prevPage() }.disabled(viewModel.offset == 0)
                Spacer()
                Text("\(min(viewModel.offset + viewModel.limit, viewModel.total))/\(viewModel.total)")
                    .font(.footnote).foregroundStyle(.secondary)
                Spacer()
                Button("Next") { viewModel.nextPage() }.disabled(viewModel.offset + viewModel.limit >= viewModel.total)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    CountryCitiesView(
        country: PreviewData.country,
        api: MockGeoDBService(),
        repo: FavoritesRepoPreviewMock()
    )
}
