//
//  RoomListView.swift
//  Jarvis
//
//  Created by Emmy on 10/29/24.
//
import SwiftUI

struct RoomListView: View {
    @ObservedObject var homeStore: HomeStore

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Room List")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Color(hex: "#47663B"))

            ForEach(homeStore.homes.first?.rooms ?? [], id: \.id) { room in
                HStack {
                    NavigationLink(destination: RoomDetailView(room: room)) {
                        Text(room.name)
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white)
                            .cornerRadius(10)
                            .shadow(radius: 2)
                            .foregroundColor(Color(hex: "#1F4529"))
                    }

                    Button(action: {
                        deleteRoom(room)
                    }) {
                        Image(systemName: "trash")
                            .foregroundColor(Color(hex: "#EED3B1"))
                            .padding()
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func deleteRoom(_ room: MockRoom) {
        if let home = homeStore.homes.first {
            home.removeRoom(room)
            homeStore.objectWillChange.send() // Notify SwiftUI to refresh the view
        }
    }
}
