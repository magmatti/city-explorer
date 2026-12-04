import SwiftUI

@main
struct CityExplorerApp: App {
    
    @MainActor private let repo = FavoritesRepositoryImpl()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView(repo: repo)
                .onAppear { OrientationLock.shared.mask = .portrait }
        }
    }
}
