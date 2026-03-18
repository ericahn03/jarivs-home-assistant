import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    let splashDuration: Double = 2.0 // 动画持续时间

    var body: some View {
        if isActive {
            MainView() // 切换到主界面
        } else {
            VStack {
                Image(systemName: "house.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.blue)

                Text("Welcome to Jarvis")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + splashDuration) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}
