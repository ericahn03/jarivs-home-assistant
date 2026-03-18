import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    let splashDuration: Double = 2.0  // Splash screen duration
    @ObservedObject var homeStore: HomeStore // Receive HomeStore instance

    var body: some View {
        NavigationView { // NavigationView wraps the entire navigation flow
            if isActive {
                WelcomeView(homeStore: homeStore) // Pass HomeStore to WelcomeView
            } else {
                VStack {
                    // App icon
                    Image(systemName: "house.fill") // Replace with your app's custom icon
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.blue)

                    Text("Welcome to Jarvis")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white) // Background color
                .onAppear {
                    // Delay for splash duration
                    DispatchQueue.main.asyncAfter(deadline: .now() + splashDuration) {
                        withAnimation {
                            self.isActive = true
                        }
                    }
                }
            }
        }
    }
}


