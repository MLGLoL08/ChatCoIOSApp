//
//  Message.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import Foundation

struct Message: Identifiable, Codable {
    let id: Int
    let content: String
    let senderId: Int
    let conversationId: Int
    let sentAt: String
}
