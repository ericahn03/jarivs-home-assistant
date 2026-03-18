import SwiftUI

@main
struct JarvisApp: App {
    @StateObject private var homeStore = HomeStore() // Shared HomeStore instance

    var body: some Scene {
        WindowGroup {
            SplashView(homeStore: homeStore) // Pass HomeStore to SplashView
        }
    }
}



