import Foundation
import HomeKit
import SwiftUI

class HomeManager: NSObject, ObservableObject, HMHomeManagerDelegate, HMAccessoryBrowserDelegate {
    let homeManager = HMHomeManager()
    let accessoryBrowser = HMAccessoryBrowser()
    
    // 发布的房间和配件列表
    @Published var rooms: [HMRoom] = []  // 当前家庭的房间列表
    @Published var accessories: [HMAccessory] = []  // 当前家庭的配件列表
    @Published var discoveredAccessories: [HMAccessory] = []  // 新搜索到的配件
    @Published var selectedHome: HMHome?  // 当前选中的家庭
    
    override init() {
        super.init()
        homeManager.delegate = self
        accessoryBrowser.delegate = self
    }
    
    // 当家庭更新时，获取家庭内的房间和配件
    func homeManagerDidUpdateHomes(_ manager: HMHomeManager) {
        if let home = homeManager.homes.first {
            self.selectedHome = home
            self.rooms = home.rooms
            self.accessories = home.accessories
        } else {
            print("没有可用的 HomeKit 家庭。")
        }
    }
    
    // 添加新房间
    func addRoom(name: String) {
        guard let home = selectedHome else { return }
        home.addRoom(withName: name) { [weak self] room, error in
            if let error = error {
                print("添加房间失败: \(error.localizedDescription)")
                return
            }
            if let room = room {
                self?.rooms.append(room)
            }
        }
    }
    
    // 删除房间
    func removeRoom(atOffsets offsets: IndexSet) {
        guard let home = selectedHome else { return }
        offsets.forEach { index in
            let room = rooms[index]
            home.removeRoom(room) { [weak self] error in
                if let error = error {
                    print("删除房间失败: \(error.localizedDescription)")
                } else {
                    self?.rooms.remove(at: index)
                }
            }
        }
    }
    
    // 添加新家庭
    func addHome() {
        // HomeKit 不支持直接从 app 添加家庭，用户需要使用系统的 Home app 来添加家庭。
        // 这里可以通过展示提示，引导用户打开 Home 应用来创建家庭。
        print("请使用 Home 应用创建新的家庭。")
    }
    
    // 删除当前家庭
    func deleteHome() {
        guard let home = selectedHome else { return }
        homeManager.removeHome(home) { error in
            if let error = error {
                print("删除家庭失败: \(error.localizedDescription)")
            } else {
                print("成功删除家庭")
            }
        }
    }
    
    // 搜索新的配件
    func addAccessory() {
        print("开始搜索新的配件...")
        discoveredAccessories.removeAll()  // 清空之前的发现
        accessoryBrowser.startSearchingForNewAccessories()  // 开始搜索
    }
    
    // 停止搜索配件
    func stopAccessorySearch() {
        accessoryBrowser.stopSearchingForNewAccessories()
        print("停止搜索配件")
    }
    
    // 当找到新配件时的回调
    func accessoryBrowser(_ browser: HMAccessoryBrowser, didFindNewAccessory accessory: HMAccessory) {
        print("找到新配件: \(accessory.name)")
        discoveredAccessories.append(accessory)
    }
    
    // 当配件被移出可发现范围时的回调
    func accessoryBrowser(_ browser: HMAccessoryBrowser, didRemoveNewAccessory accessory: HMAccessory) {
        print("移除可发现的配件: \(accessory.name)")
        discoveredAccessories.removeAll { $0.uniqueIdentifier == accessory.uniqueIdentifier }
    }
    
    // 移除当前家庭中的配件
    func removeAccessory(_ accessory: HMAccessory) {
        guard let home = selectedHome else { return }
        home.removeAccessory(accessory) { error in
            if let error = error {
                print("删除配件失败: \(error.localizedDescription)")
            } else {
                self.accessories.removeAll { $0.uniqueIdentifier == accessory.uniqueIdentifier }
                print("配件成功移除")
            }
        }
    }
    
    // 选择家庭
    func selectHome(_ home: HMHome) {
        selectedHome = home
        rooms = home.rooms
        accessories = home.accessories
    }

}
