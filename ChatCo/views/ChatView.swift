//
//  ChatView.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import SwiftUI

struct ChatView: View {
    let conversation: Conversation
    @State private var messages: [Message] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(messages) { message in
                            HStack {
                                if message.senderId == 1 {
                                    Spacer()
                                    Text(message.content)
                                        .padding(12)
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                } else {
                                    Text(message.content)
                                        .padding(12)
                                        .background(Color.gray.opacity(0.2))
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding()
                }
                HStack(spacing: 10) {
                    TextField("Nachricht...", text: .constant(""))
                        .textFieldStyle(.roundedBorder)
                    
                    Button("Senden") {
                    }
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle(conversation.title)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadMessages()
            }
            .toolbarBackground(.visible, for: .navigationBar)
                    .toolbarBackground(Color(.systemBackground), for: .navigationBar)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Image(systemName: "chevron.left")
                        }
                    }
        }
    }

    func loadMessages() {
        guard let url = URL(string: "http://localhost:8080/api/conversations/\(conversation.id)/messages") else { return }

        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let decodedMessages = try? JSONDecoder().decode([Message].self, from: data) else {
                return
            }

            DispatchQueue.main.async {
                self.messages = decodedMessages
            }
        }.resume()
    }
}
#Preview {
    ChatView(conversation: Conversation(id: 0, title: "Peter"))
}
