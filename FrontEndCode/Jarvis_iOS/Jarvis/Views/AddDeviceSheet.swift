//
//  AddDeviceSheet.swift
//  Jarvis
//
//  Created by Emmy on 11/24/24.
//

import SwiftUI

struct AddDeviceSheet: View {
    @ObservedObject var room: MockRoom
    @State private var deviceName: String = ""
    @State private var deviceType: String = ""
    @Environment(\.presentationMode) private var presentationMode // For dismissing the sheet

    var body: some View {
        ZStack {
            // Background color
            Color(hex: "#E8ECD7")
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Add Device")
                    .font(.headline)
                    .foregroundColor(Color(hex: "#1F4529")) // Dark green
                    .padding()

                // Input fields
                TextField("Device Name", text: $deviceName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                TextField("Device Type", text: $deviceType)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                // Add Device Button
                Button(action: {
                    addDevice()
                }) {
                    Text("Add Device")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: 150)
                        .background(Color(hex: "#47663B")) // Mid-green
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                }

                Spacer()
            }
            .padding()
        }
    }

    private func addDevice() {
        // Validate input
        guard !deviceName.isEmpty, !deviceType.isEmpty else { return }
        
        // Add new device
        let newDevice = MockDevice(name: deviceName, type: deviceType, isOn: false)
        room.addDevice(name: newDevice.name, type: newDevice.type)
        
        // Reset fields
        deviceName = ""
        deviceType = ""

        // Dismiss sheet
        presentationMode.wrappedValue.dismiss()
    }
}
