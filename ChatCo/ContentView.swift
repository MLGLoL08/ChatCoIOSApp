//
//  ContentView.swift
//  ChatCo
//
//  Created by Sebastian on 21.04.26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                ConversationListView()
            }
            .tabItem {
                Label("Chats", systemImage: "message")
            }
        }
    }
}

#Preview {
    ContentView()
}
