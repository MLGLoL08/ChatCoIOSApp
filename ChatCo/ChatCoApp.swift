//
//  ChatCoApp.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import SwiftUI

@main
struct ChatCoApp: App {
    @StateObject private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
        }
    }
}
