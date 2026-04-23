//
//  LoginRequest.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import Foundation

struct LoginRequest: Codable, Sendable {
    let username: String
    let password: String
}
