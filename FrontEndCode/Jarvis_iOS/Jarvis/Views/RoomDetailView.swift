import SwiftUI

struct RoomDetailView: View {
    @ObservedObject var room: MockRoom
    @State private var showAddDeviceSheet = false

    var body: some View {
        ZStack {
            Color(hex: "#E8ECD7").ignoresSafeArea()

            VStack(spacing: 20) {
                Text(room.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "#1F4529"))
                    .padding()

                ScrollView {
                    ForEach(room.devices) { device in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(device.name)
                                    .font(.headline)
                                    .foregroundColor(Color(hex: "#1F4529"))
                                Text("Type: \(device.type)")
                                    .font(.subheadline)
                                    .foregroundColor(Color(hex: "#47663B"))
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { device.isOn },
                                set: { newValue in
                                    room.toggleDeviceState(device)
                                }
                            ))
                            .labelsHidden()

                            Button(action: {
                                room.removeDevice(device) // Delete device
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                                    .padding(.leading, 10)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(radius: 2)
                    }
                }
                .padding(.horizontal)

                Button(action: {
                    showAddDeviceSheet.toggle()
                }) {
                    Text("Add Device")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: 150)
                        .background(Color(hex: "#47663B"))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                }
            }
        }
        .sheet(isPresented: $showAddDeviceSheet) {
            AddDeviceSheet(room: room) // Reference to AddDeviceSheet
        }
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

