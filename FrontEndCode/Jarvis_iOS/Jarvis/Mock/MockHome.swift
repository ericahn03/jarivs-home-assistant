import Foundation
import Combine

// MockDevice represents a device in the room
struct MockDevice: Identifiable {
    let id = UUID()
    var name: String
    var type: String
    var isOn: Bool
}

// MockRoom represents a room in the home
class MockRoom: ObservableObject, Identifiable {
    let id = UUID()
    @Published var name: String
    @Published var devices: [MockDevice]

    init(name: String, devices: [MockDevice] = []) {
        self.name = name
        self.devices = devices
    }

    // Toggle the state of a specific device
    func toggleDeviceState(_ device: MockDevice) {
        if let index = devices.firstIndex(where: { $0.id == device.id }) {
            devices[index].isOn.toggle()
        }
    }

    // Remove a device
    func removeDevice(_ device: MockDevice) {
        devices.removeAll { $0.id == device.id }
    }

    // Add a new device
    func addDevice(name: String, type: String, isOn: Bool = false) {
        let newDevice = MockDevice(name: name, type: type, isOn: isOn)
        devices.append(newDevice)
    }
}

// MockHome represents a home
class MockHome: ObservableObject, Identifiable {
    let id = UUID()
    @Published var name: String
    @Published var rooms: [MockRoom]

    init(name: String, rooms: [MockRoom] = []) {
        self.name = name
        self.rooms = rooms
    }

    // Add a new room
    func addRoom(name: String) {
        let newRoom = MockRoom(name: name)
        rooms.append(newRoom)
    }

    // Remove a room
    func removeRoom(_ room: MockRoom) {
        rooms.removeAll { $0.id == room.id }
    }
}



