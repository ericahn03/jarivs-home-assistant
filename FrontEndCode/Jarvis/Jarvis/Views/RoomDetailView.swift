import SwiftUI

struct RoomDetailView: View {
    @EnvironmentObject var viewModel: RoomViewModel
    var room: Room
    @State private var editingDeviceID: String? // 用于跟踪当前正在编辑的设备
    @State private var newDeviceName: String = ""

    var body: some View {
        VStack(alignment: .leading) {
            // 编辑房间名称
            HStack {
                TextField("Room Name", text: Binding(
                    get: { room.name },
                    set: { newName in
                        if let index = viewModel.rooms.firstIndex(where: { $0.id == room.id }) {
                            viewModel.rooms[index].name = newName
                            viewModel.saveRooms()
                        }
                    }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.title)
                Spacer()
            }
            .padding()

            // 添加新设备
            HStack {
                TextField("Enter new device name", text: $newDeviceName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button(action: {
                    if !newDeviceName.isEmpty {
                        viewModel.addDevice(to: room.id, name: newDeviceName)
                        newDeviceName = ""
                    }
                }) {
                    Label("Add Device", systemImage: "plus")
                }
            }
            .padding()

            // 设备列表
            List {
                ForEach(viewModel.devices.filter { room.deviceIds.contains($0.id) }) { device in
                    HStack {
                        if editingDeviceID == device.id {
                            // 编辑设备名称
                            VStack(alignment: .leading) {
                                TextField("Device Name", text: Binding(
                                    get: { device.name },
                                    set: { newName in
                                        if let index = viewModel.devices.firstIndex(where: { $0.id == device.id }) {
                                            viewModel.devices[index].name = newName
                                            viewModel.saveDevices()
                                        }
                                    }
                                ))
                                .textFieldStyle(RoundedBorderTextFieldStyle())

                                // 编辑设备状态
                                TextField("Device Status", text: Binding(
                                    get: { device.status },
                                    set: { newStatus in
                                        if let index = viewModel.devices.firstIndex(where: { $0.id == device.id }) {
                                            viewModel.devices[index].status = newStatus
                                            viewModel.saveDevices()
                                        }
                                    }
                                ))
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        } else {
                            VStack(alignment: .leading) {
                                Text(device.name)
                                    .font(.headline)
                                Text("Type: \(device.type)")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Status: \(device.status)")
                                    .font(.subheadline)
                                    .foregroundColor(.blue)
                            }
                        }
                        Spacer()

                        // 编辑按钮
                        Button(action: {
                            editingDeviceID = (editingDeviceID == device.id) ? nil : device.id
                        }) {
                            Image(systemName: editingDeviceID == device.id ? "checkmark.circle" : "pencil")
                                .foregroundColor(editingDeviceID == device.id ? .green : .blue)
                        }
                        .buttonStyle(BorderlessButtonStyle())

                        // 删除按钮
                        Button(action: {
                            viewModel.devices.removeAll { $0.id == device.id }
                            if let roomIndex = viewModel.rooms.firstIndex(where: { $0.id == room.id }) {
                                viewModel.rooms[roomIndex].devices.removeAll { $0["$oid"] == device.id }
                            }
                            viewModel.saveDevices()
                            viewModel.saveRooms()
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                }
            }

            Spacer()
        }
        .padding()
    }
}
