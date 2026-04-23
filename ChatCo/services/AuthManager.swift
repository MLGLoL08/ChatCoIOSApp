//
//  AuthManager.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

import Foundation
internal import Combine

@MainActor
final class AuthManager: ObservableObject {
    @Published var isLoggedIn = false
    @Published var username: String? = nil
    @Published var displayName: String? = nil
    @Published var mail: String? = nil
}
