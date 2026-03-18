import SwiftUI

struct MainView: View {
    @EnvironmentObject var viewModel: RoomViewModel
    @State private var selectedRoom: Room?
    @State private var editingRoomID: String? // 用于跟踪当前正在编辑的房间

    var body: some View {
        NavigationSplitView {
            List(viewModel.rooms, id: \.id, selection: $selectedRoom) { room in
                HStack {
                    if editingRoomID == room.id {
                        // 编辑房间名称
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
                    } else {
                        Text(room.name)
                            .font(.headline)
                            .onTapGesture {
                                selectedRoom = room
                            }
                    }
                    Spacer()
                    // 编辑按钮
                    Button(action: {
                        editingRoomID = (editingRoomID == room.id) ? nil : room.id
                    }) {
                        Image(systemName: editingRoomID == room.id ? "checkmark.circle" : "pencil")
                            .foregroundColor(editingRoomID == room.id ? .green : .blue)
                    }
                    .buttonStyle(BorderlessButtonStyle())

                    // 删除按钮
                    Button(action: {
                        viewModel.rooms.removeAll { $0.id == room.id }
                        viewModel.saveRooms()
                        if selectedRoom?.id == room.id {
                            selectedRoom = nil
                        }
                    }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(BorderlessButtonStyle())
                }
            }
            .navigationTitle("Rooms")
        } detail: {
            if let room = selectedRoom {
                RoomDetailView(room: room)
            } else {
                Text("Select a Room")
                    .font(.title)
                    .foregroundColor(.gray)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .automatic) {
                Button(action: { viewModel.addRoom(name: "New Room") }) {
                    Label("Add Room", systemImage: "plus")
                }
                Button(action: { viewModel.refreshFromDB() }) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                Button(action: { viewModel.syncToDB() }) {
                    Label("Sync to DB", systemImage: "icloud.and.arrow.up")
                }
            }
        }
    }
}
