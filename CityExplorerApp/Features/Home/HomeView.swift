import SwiftUI

struct HomeView: View {
    
    @StateObject private var viewModel: CountriesViewModel
    
    private let api: GeoDBService
    private let repo: FavoritesRepository
    
    init(api: GeoDBService, repo: FavoritesRepository) {
        self.api = api
        self.repo = repo
        _viewModel = StateObject(wrappedValue: CountriesViewModel(api: api))
    }
    
    var body: some View {
        VStack(spacing: 12) {
            GradientHeader(
                title: LocalizedStringKey("Home"),
                subtitle: LocalizedStringKey("Browse & pick a country")
            )
            .padding()
            
            HStack {
                TextField("Search country or code…", text: $viewModel.query)
                    .textFieldStyle(.roundedBorder)
                Button("Search") { viewModel.offset = 0; viewModel.reload() }
            }
            .padding(.horizontal)
            
            Picker("Sort", selection: $viewModel.sortAsc) {
                Text("A → Z").tag(true)
                Text("Z → A").tag(false)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .onChange(of: viewModel.sortAsc) { viewModel.offset = 0; viewModel.reload() }
            
            if viewModel.isLoading {
                ProgressView("Loading…").padding()
            }
            
            if viewModel.loadFailed {
                LoadErrorView { viewModel.retry() }
            }
            
            List {
                ForEach(viewModel.items) { country in
                    NavigationLink {
                        CountryCitiesView(
                            country: country,
                            api: api,
                            repo: repo
                        )
                    } label: {
                        HStack(spacing: 12) {
                            Text(country.flagEmoji ?? "🌍").font(.largeTitle)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(country.name).font(.headline)
                                Text(country.countryCode).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 6)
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
                Button("Next") { viewModel.nextPage() }
                    .disabled(viewModel.offset + viewModel.limit >= viewModel.total)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .navigationTitle("")
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        HomeView(
            api: MockGeoDBService(),
            repo: FavoritesRepoPreviewMock()
        )
    }
}
