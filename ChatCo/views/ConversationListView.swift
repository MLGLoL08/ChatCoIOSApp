//
//  ConversationListView.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import SwiftUI

struct ConversationListView: View {
    let conversations: [Conversation] = [
        Conversation(id: 1, title: "Peter", lastMessage: "Okay passt danke", lastMessageTime: "06.07.25"),
        Conversation(id: 2, title: "Anna", lastMessage: "Bin gleich da", lastMessageTime: "05.07.25"),
        Conversation(id: 3, title: "Max", lastMessage: "Passt für mich", lastMessageTime: "04.07.25"),
        Conversation(id: 4, title: "Clara", lastMessage: "Hab dir das Foto geschickt", lastMessageTime: "03.07.25"),
        Conversation(id: 5, title: "Ben", lastMessage: "Melden uns später", lastMessageTime: "02.07.25")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(conversations) { conversation in
                            NavigationLink {
                                ChatView(conversation: conversation)
                            } label: {
                                ConversationRow(conversation: conversation)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 6)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbarBackground(Color(.systemBackground), for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Text("Chats")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                    }
                }

        }
    }
    
    struct ConversationRow: View {
        let conversation: Conversation
        
        var body: some View {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .frame(width: 58, height: 58)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top) {
                        Text(conversation.title)
                            .font(.system(size: 19, weight: .semibold))
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(conversation.lastMessageTime ?? "")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 6) {
                        Text(conversation.lastMessage ?? "")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        
                        Spacer(minLength: 0)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 0.5)
                    .padding(.leading, 86)
            }
        }
    }
}

    #Preview {
        ConversationListView()
    }
