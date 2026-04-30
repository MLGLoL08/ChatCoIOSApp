//
//  AuthManager.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//

// AuthManager.swift
import Foundation
import Combine

class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var isLoggedIn: Bool = false

    var token: String? {
        get { UserDefaults.standard.string(forKey: "auth_token") }
        set { UserDefaults.standard.set(newValue, forKey: "auth_token"); isLoggedIn = newValue != nil }
    }
    var username: String? {
        get { UserDefaults.standard.string(forKey: "username") }
        set { UserDefaults.standard.set(newValue, forKey: "username") }
    }
    var displayName: String? {          // ← NEU
        get { UserDefaults.standard.string(forKey: "display_name") }
        set { UserDefaults.standard.set(newValue, forKey: "display_name") }
    }
    var mail: String? {                 // ← NEU
        get { UserDefaults.standard.string(forKey: "mail") }
        set { UserDefaults.standard.set(newValue, forKey: "mail") }
    }

    func logout() {
        token = nil
        username = nil
        displayName = nil
        mail = nil
    }
}
