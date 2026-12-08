import SwiftUI

struct RootView: View {
    
    enum Tab: Hashable { case home, favorites, profile }
    
    @State private var selection: Tab = .home
    
    let api: GeoDBService
    let repo: FavoritesRepository
    
    var body: some View {
        TabView(selection: $selection) {
            
            // HOME
            NavigationStack {
                HomeView(api: api, repo: repo)
                    .navigationTitle("Home")
                    .toolbarTitleDisplayMode(.inline)
            }
            .tabItem { Label("Home", systemImage: "house") }
            .tag(Tab.home)
            
            // FAVORITES
            NavigationStack {
                FavoritesView(api: api, repo: repo)
                    .navigationTitle("Favorites")
                    .toolbarTitleDisplayMode(.inline)
            }
            .tabItem { Label("Favorites", systemImage: "star") }
            .tag(Tab.favorites)
            
            // PROFILE
            NavigationStack {
                ProfileView()
                    .navigationTitle("Profile")
                    .toolbarTitleDisplayMode(.inline)
                    .allowsLandscape()
            }
            .tabItem { Label("Profile", systemImage: "person") }
            .tag(Tab.profile)
        }
    }
}

#Preview {
    RootView(api: MockGeoDBService(), repo: FavoritesRepoPreviewMock())
}
