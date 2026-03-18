import SwiftUI
import HomeKit

struct AddDeviceView: View {
    @ObservedObject var homeManager: HomeManager

    var body: some View {
        VStack {
            // List of discovered accessories
            List(homeManager.discoveredAccessories, id: \.uniqueIdentifier) { accessory in
                Button(action: {
                    // Pair the selected accessory to the home
                    print("Pairing accessory: \(accessory.name)")
                    // This should be where the pairing logic would go
                }) {
                    Text(accessory.name)
                }
            }
            .onAppear {
                // Start searching for new devices when this view appears
                homeManager.addAccessory()
            }
            .onDisappear {
                // Stop searching when this view disappears
                homeManager.stopAccessorySearch()
            }

            // Inform the user if no new accessories are found
            if homeManager.discoveredAccessories.isEmpty {
                Text("No new devices found.")
                    .foregroundColor(.gray)
                    .padding()
            }
        }
        .navigationTitle("Add New Device")
    }
}
