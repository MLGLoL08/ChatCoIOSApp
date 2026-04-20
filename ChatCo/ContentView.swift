//
//  ContentView.swift
//  ChatCo
//
//  Created by Sebastian on 21.04.26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
            ChatView(conversation: Conversation(id: 0, title: "Test"))
    }
}

#Preview {
    ContentView()
}
