import SwiftUI

struct MainView: View {
    @ObservedObject var homeStore: HomeStore
    @State private var showAddRoomSheet = false
    @State private var newRoomName: String = ""
    @Environment(\.presentationMode) var presentationMode // For back button

    var body: some View {
        ZStack {
            Color(hex: "#E8ECD7").ignoresSafeArea()

            VStack(spacing: 20) {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss() // Back to WelcomeView
                    }) {
                        Image(systemName: "arrow.left")
                            .foregroundColor(Color(hex: "#47663B"))
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                    }
                    Spacer()
                }
                .padding(.horizontal)

                Text("Welcome Home")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "#1F4529"))

                Text("Manage your rooms.")
                    .font(.title3)
                    .foregroundColor(Color(hex: "#47663B"))

                RoomListView(homeStore: homeStore)

                Button(action: {
                    showAddRoomSheet = true
                }) {
                    Text("Add Room")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: 150)
                        .background(Color(hex: "#47663B"))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showAddRoomSheet) {
            VStack {
                Text("Add Room")
                    .font(.headline)
                    .padding()

                TextField("Enter room name", text: $newRoomName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()

                Button("Add Room") {
                    if !newRoomName.isEmpty {
                        homeStore.homes.first?.addRoom(name: newRoomName)
                        newRoomName = ""
                        showAddRoomSheet = false
                        homeStore.objectWillChange.send() // Notify SwiftUI to refresh
                    }
                }
                .padding()
                .background(Color(hex: "#47663B"))
                .foregroundColor(.white)
                .cornerRadius(10)

                Spacer()
            }
            .padding()
        }
    }
}

