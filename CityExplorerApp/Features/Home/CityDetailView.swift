import SwiftUI
import MapKit

struct CityDetailView: View {

    @StateObject private var viewModel: CityDetailsViewModel

    private let fallbackName: String
    private let countryCode: String
    private let region: String?
    private let cityId: String

    init(
        cityId: String,
        displayName: String,
        countryCode: String,
        region: String?,
        api: GeoDBService,
        repo: FavoritesRepository
    ) {
        _viewModel = StateObject(wrappedValue: CityDetailsViewModel(cityId: cityId, api: api, repo: repo))
        self.fallbackName = displayName
        self.countryCode = countryCode
        self.region = region
        self.cityId = cityId
    }

    private var headerTitle: String {
        let name = viewModel.city?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if name.isEmpty { return fallbackName }
        return name
    }

    private var baseFavorite: FavoriteCity {
        FavoriteCity(
            id: viewModel.city?.id ?? cityId,
            name: headerTitle,
            countryCode: countryCode,
            region: viewModel.city?.region ?? region
        )
    }

    var body: some View {
        VStack(spacing: 12) {
            GradientHeader(title: headerTitle, subtitle: countryCode)
                .padding(.horizontal)

            Group {
                if viewModel.isLoading {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemGroupedBackground))
                        .frame(height: 240)
                        .overlay(ProgressView())
                } else if let city = viewModel.city, city.latitude != 0 || city.longitude != 0 {
                    Map(initialPosition: .region(
                        MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: city.latitude, longitude: city.longitude),
                            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
                        )
                    ))
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemGroupedBackground))
                        .frame(height: 240)
                        .overlay(Text("Map unavailable").foregroundStyle(.secondary))
                }
            }
            .padding(.horizontal)
            
            List {
                if viewModel.isLoading {
                    Section("Details") {
                        ProgressView("Loading…")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                    }
                } else if let city = viewModel.city {
                    Section("Details") {
                        LabeledContent("Population", value: city.population.map { "\($0)" } ?? "—")
                        LabeledContent("Timezone", value: city.timezone ?? "—")
                        LabeledContent("Coords", value: String(format: "%.4f, %.4f", city.latitude, city.longitude))
                    }
                } else if viewModel.loadFailed {
                    Section("Details") {
                        LoadErrorView { viewModel.load() }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.systemBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavorite(baseFavorite)
                    if let city = viewModel.city {
                        viewModel.mergeFavoriteDetails(
                            id: baseFavorite.id,
                            latitude: city.latitude,
                            longitude: city.longitude,
                            population: city.population,
                            timezone: city.timezone
                        )
                    }
                } label: {
                    Image(systemName: viewModel.isFavorite(baseFavorite.id) ? "heart.fill" : "heart")
                           .accessibilityLabel(viewModel.isFavorite(baseFavorite.id)
                                               ? "Remove from favorites"
                                               : "Add to favorites")
                }
            }
        }
        .onChange(of: viewModel.city) { _, newValue in
            guard let city = newValue else { return }
            viewModel.mergeFavoriteDetails(
                id: baseFavorite.id,
                latitude: city.latitude, longitude: city.longitude,
                population: city.population, timezone: city.timezone
            )
        }
    }
}

#Preview {
    CityDetailView(
        cityId: "mock:PL:Warsaw",
        displayName: "Warsaw",
        countryCode: "PL",
        region: "Mazowieckie",
        api: MockGeoDBService(),
        repo: FavoritesRepoPreviewMock()
    )
}
