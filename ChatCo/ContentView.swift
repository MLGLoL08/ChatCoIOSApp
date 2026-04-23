//
//  ContentView.swift
//  ChatCo
//
//  Created by Sebastian on 21.04.26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authManager: AuthManager

    var body: some View {
        Group {
            if authManager.isLoggedIn {
                TabView {
                    ConversationListView()
                        .tabItem {
                            Label("Chats", systemImage: "message")
                        }

                    CalendarView()
                        .tabItem {
                            Label("Kalender", systemImage: "calendar")
                        }
                }
            } else {
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
}
