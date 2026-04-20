//
//  ConversationListView.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import SwiftUI

struct ConversationListView: View {

    // Dummy Chats
    let conversations = [
        Conversation(id: 1, title: "Max"),
        Conversation(id: 2, title: "Allgemein"),
        Conversation(id: 3, title: "Projekt Chat")
    ]

    var body: some View {
        NavigationStack {
            List(conversations) { conversation in
                NavigationLink {
                    ChatView(conversation: conversation)
                } label: {
                    Text(conversation.title)
                }
            }
            .navigationTitle("Chats")
        }
    }
}

#Preview {
    ConversationListView()
}
