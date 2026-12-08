import SwiftUI

@main
struct CityExplorerApp: App {
    
    @MainActor private let repo = FavoritesRepositoryImpl()
    private let api: GeoDBService = LiveGeoDBService()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView(api: api, repo: repo)
                .onAppear { OrientationLock.shared.mask = .portrait }
        }
    }
}
