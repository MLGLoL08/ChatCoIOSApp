//
//  LoginResponse.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import Foundation

struct LoginResponse: Decodable {
    let success: Bool
    let username: String
    let displayName: String?   
    let mail: String?
    let token: String
}
