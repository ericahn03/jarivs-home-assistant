//
//  WelcomeView.swift
//  Jarvis
//
//  Created by Emmy on 11/24/24.
//

import SwiftUI

struct WelcomeView: View {
    @ObservedObject var homeStore: HomeStore // Receive HomeStore instance

    var body: some View {
        ZStack {
            // Background image
            Image(uiImage: UIImage(contentsOfFile: "/Users/syja/Desktop/Emory/Senior/CS370/cozy_photo.png")!)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack {
                Spacer()

                // Welcome message
                Text("Welcome Back Home!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(radius: 5)
                    .padding(.bottom, 10)

                Text("How may I help you have a great day?")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .shadow(radius: 3)
                    .padding(.bottom, 30)

                // Navigation button to MainView
                NavigationLink(destination: MainView(homeStore: homeStore)) { // Pass HomeStore to MainView
                    Text("Get Started")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: 200)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.7)) // Softer background with transparency
                                .shadow(radius: 5)
                        )
                        .foregroundColor(.black)
                        .padding(.horizontal, 40)
                }

                Spacer()
            }
        }
    }
}
