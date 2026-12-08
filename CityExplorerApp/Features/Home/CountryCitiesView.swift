import SwiftUI

struct CountryCitiesView: View {
    
    @StateObject var vm: CitiesViewModel
    
    private let api: GeoDBService

    init(country: Country, api: GeoDBService, repo: FavoritesRepository) {
        self.api = api
        _vm = StateObject(wrappedValue: CitiesViewModel(country: country, api: api, repo: repo))
    }

    var body: some View {
        VStack(spacing: 12) {
            GradientHeader(title: vm.country.name, subtitle: vm.country.countryCode)
                .padding(.horizontal)

            HStack {
                TextField("Search city…", text: $vm.query)
                    .textFieldStyle(.roundedBorder)
                Button("Search") { vm.offset = 0; vm.reload() }
            }
            .padding(.horizontal)

            if vm.isLoading { ProgressView("Loading…").padding() }
            
            if vm.loadFailed { LoadErrorView { vm.retry() } }

            List {
                ForEach(vm.items) { city in
                    let fav = FavoriteCity(
                        id: city.id,
                        name: city.name,
                        countryCode: vm.country.countryCode,
                        region: city.region
                    )

                    HStack {
                        NavigationLink {
                            CityDetailView(
                                cityId: city.id,
                                displayName: city.name,
                                countryCode: vm.country.countryCode,
                                region: city.region,
                                api: api,
                                repo: vm.favoritesRepo
                            )
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(city.name).font(.headline)
                                Text(city.region ?? vm.country.countryCode)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }

                        Spacer(minLength: 12)

                        Button { vm.toggle(fav) } label: {
                            Image(systemName: vm.isFavorite(id: fav.id) ? "heart.fill" : "heart")
                                .foregroundStyle(.pink.opacity(0.95))
                                .font(.title3)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 6)
                    .swipeActions {
                        Button { vm.toggle(fav) } label: {
                            Label(vm.isFavorite(id: fav.id) ? "Unfavorite" : "Favorite",
                                  systemImage: vm.isFavorite(id: fav.id) ? "heart.slash" : "heart.fill")
                        }
                        .tint(.pink)
                    }
                }
            }
            .listStyle(.plain)

            HStack {
                Button("Prev") { vm.prevPage() }.disabled(vm.offset == 0)
                Spacer()
                Text("\(min(vm.offset + vm.limit, vm.total))/\(vm.total)")
                    .font(.footnote).foregroundStyle(.secondary)
                Spacer()
                Button("Next") { vm.nextPage() }.disabled(vm.offset + vm.limit >= vm.total)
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
