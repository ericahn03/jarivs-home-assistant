import SwiftUI

@main
struct JarvisApp: App {
    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(RoomViewModel.shared) // 注入 RoomsViewModel
        }
    }
}
