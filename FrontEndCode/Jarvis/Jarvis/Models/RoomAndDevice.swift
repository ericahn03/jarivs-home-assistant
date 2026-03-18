import Foundation

struct Device: Codable, Identifiable {
    var id: String { _id["$oid"] ?? UUID().uuidString }
    var _id: [String: String]
    var name: String
    var room: [String: String]
    var status: String
    var type: String

    var roomId: String {
        room["$oid"] ?? "Unknown Room"
    }
}


struct Room: Codable, Identifiable, Hashable {
    var id: String { _id["$oid"] ?? UUID().uuidString }
    var _id: [String: String]
    var name: String
    var devices: [[String: String]]

    var deviceIds: [String] {
        devices.compactMap { $0["$oid"] }
    }

    // 手动实现 Hashable
    static func == (lhs: Room, rhs: Room) -> Bool {
        return lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

