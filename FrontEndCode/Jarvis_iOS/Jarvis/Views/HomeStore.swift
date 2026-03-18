//
//  HomeStore.swift
//  Jarvis
//
//  Created by Emmy on 10/29/24.

import Foundation
import Combine

// HomeStore manages a collection of homes
class HomeStore: ObservableObject {
    @Published var homes: [MockHome] = sampleHomes
}

// Sample data for testing
let sampleHomes = [
    MockHome(name: "Default Home", rooms: [
        MockRoom(name: "Living Room", devices: [
            MockDevice(name: "TV", type: "Electronics", isOn: false),
            MockDevice(name: "Speaker", type: "Audio", isOn: true)
        ]),
        MockRoom(name: "Kitchen", devices: []),
        MockRoom(name: "Bathroom", devices: [])
    ])
]

