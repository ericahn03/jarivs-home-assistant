import SwiftUI
import HomeKit

struct DeviceManagementView: View {
    @ObservedObject var homeManager = HomeManager()

    var body: some View {
        NavigationView {
            VStack {
                // List of all connected accessories
                List(homeManager.accessories, id: \.uniqueIdentifier) { accessory in
                    NavigationLink(destination: DeviceDetailView(accessory: accessory, homeManager: homeManager)) {
                        Text(accessory.name)
                    }
                }
                .navigationTitle("Smart Devices")
                
                // Button to add a new accessory
                Button(action: {
                    homeManager.addAccessory()
                }) {
                    Text("Add New Device")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
            }
        }
    }
}
