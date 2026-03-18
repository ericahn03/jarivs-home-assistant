import SwiftUI
import HomeKit

struct DeviceDetailView: View {
    var accessory: HMAccessory
    @ObservedObject var homeManager: HomeManager

    var body: some View {
        VStack(spacing: 20) {
            Text("Device: \(accessory.name)")
                .font(.largeTitle)

            // Show services and characteristics of the accessory
            ForEach(accessory.services, id: \.uniqueIdentifier) { service in
                Text("Service: \(service.name)")
                    .font(.headline)

                ForEach(service.characteristics, id: \.uniqueIdentifier) { characteristic in
                    Text("Characteristic: \(characteristic.metadata?.description ?? "N/A")")
                        .font(.subheadline)
                }
            }

            Spacer()

            // Button to remove the accessory
            Button(action: {
                homeManager.removeAccessory(accessory)
            }) {
                Text("Remove Device")
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
            }
        }
        .padding()
        .navigationTitle(accessory.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

