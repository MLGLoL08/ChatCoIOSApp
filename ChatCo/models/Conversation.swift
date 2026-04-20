//
//  Conversation+.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import Foundation

struct Conversation: Identifiable, Codable {
    let id: Int
    let title: String
    let lastMessage: String?
    let lastMessageTime: String?
}
