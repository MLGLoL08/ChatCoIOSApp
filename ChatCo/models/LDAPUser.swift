//
//  LDAPUser.swift
//  ChatCo
//
//  Created by Sebastian on 23.04.26.
//
import Foundation

struct LDAPUser: Identifiable, Codable, Sendable {
    let id: String           
    let displayName: String
    let email: String
}
