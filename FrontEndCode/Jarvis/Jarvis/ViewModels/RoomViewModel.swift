import Foundation
import Combine

class RoomViewModel: ObservableObject {
    static let shared = RoomViewModel()

    @Published var rooms: [Room] = []
    @Published var devices: [Device] = []

    private let roomsFilePath = "/Users/fengtianning/Desktop/Vislit/CS370/Jarvis/Jarvis/Data/rooms.json"
    private let devicesFilePath = "/Users/fengtianning/Desktop/Vislit/CS370/Jarvis/Jarvis/Data/devices.json"
    private let exportScriptPath = "/Users/fengtianning/Desktop/Vislit/CS370/Jarvis/Jarvis/Utilities/export_mongo.sh"
    private let importScriptPath = "/Users/fengtianning/Desktop/Vislit/CS370/Jarvis/Jarvis/Utilities/import_mongo.sh"


    private init() {
        loadRoomsAndMatchDevices()
    }

    // 加载房间和设备数据
    func loadRoomsAndMatchDevices() {
        if let loadedRooms: [Room] = loadJSON(from: roomsFilePath) {
            rooms = loadedRooms
        } else {
            print("Failed to load rooms or file is empty.")
            rooms = []
        }

        if let loadedDevices: [Device] = loadJSON(from: devicesFilePath) {
            devices = loadedDevices
        } else {
            print("Failed to load devices or file is empty.")
            devices = []
        }

        // 打印调试信息
        print("Loaded rooms: \(rooms)")
        print("Loaded devices: \(devices)")

        // 检查房间和设备的匹配关系
        for room in rooms {
            let matchedDevices = devices.filter { room.deviceIds.contains($0.id) }
            print("Room \(room.name) has devices: \(matchedDevices.map { $0.name })")
        }
    }
    


    // 保存房间和设备数据
    func saveRooms() {
        saveJSON(rooms, to: roomsFilePath)
    }

    func saveDevices() {
        saveJSON(devices, to: devicesFilePath)
    }
    
    func addRoom(name: String) {
        let newRoom = Room(
            _id: ["$oid": generateMongoDBObjectID()], // 使用生成的合法 ObjectID
            name: name,
            devices: []
        )
        rooms.append(newRoom)
        saveRooms()
        print("Added new room: \(newRoom)") // 打印调试信息
    }



    // 添加设备到房间
    func addDevice(to roomID: String, name: String, type: String = "unknown", status: String = "unknown") {
        // 使用 generateMongoDBObjectID 生成合法的 ObjectID
        let newDeviceID = generateMongoDBObjectID()

        let newDevice = Device(
            _id: ["$oid": newDeviceID],
            name: name,
            room: ["$oid": roomID],
            status: status,
            type: type
        )

        devices.append(newDevice)

        if let index = rooms.firstIndex(where: { $0.id == roomID }) {
            rooms[index].devices.append(["$oid": newDeviceID]) // 确保添加的设备ID格式正确
        }

        saveRooms()
        saveDevices()
    }

    // 生成合法 MongoDB ObjectID 的辅助方法
    func generateMongoDBObjectID() -> String {
        let hexCharacters = "0123456789abcdef"
        return String((0..<24).map { _ in hexCharacters.randomElement()! })
    }



    // 执行脚本
    private func executeShellScript(at path: String, completion: (() -> Void)? = nil) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.arguments = [path]

        do {
            try process.run()
            process.waitUntilExit()
            print("Script at \(path) executed successfully.")
            completion?()
        } catch {
            print("Error running script at \(path): \(error)")
        }
    }
    


    // 刷新数据
    func refreshFromDB() {
        executeShellScript(at: exportScriptPath) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.loadRoomsAndMatchDevices()
            }
        }
    }


    // 同步数据到数据库
    func syncToDB() {
        executeShellScript(at: importScriptPath)
    }

    private func loadJSON<T: Codable>(from path: String) -> T? {
        let fileURL = URL(fileURLWithPath: path)
        
        // 检查文件是否存在
        if !FileManager.default.fileExists(atPath: path) {
            print("File does not exist at path: \(path)")
            return nil
        }

        // 尝试读取文件
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            let decodedData = try decoder.decode(T.self, from: data)
            print("Successfully loaded JSON from \(path): \(decodedData)")
            return decodedData
        } catch {
            print("Failed to decode JSON from \(path): \(error)")
            return nil
        }
    }


    // 保存 JSON 数据
    private func saveJSON<T: Codable>(_ object: T, to path: String) {
        let fileURL = URL(fileURLWithPath: path)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(object) {
            try? data.write(to: fileURL)
        }
    }
}
