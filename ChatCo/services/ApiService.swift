//
//  ApiService.swift
//  ChatCo
//
//  Created by Sebastian on 20.04.26.
//
import Foundation

final class ApiService: NSObject, URLSessionDelegate {
    
    private let baseURL = "https://chat-co.net/api"
    private var session: URLSession!
    
    override init() {
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
    }
    
    func login(username: String, password: String) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/login") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(LoginRequest(username: username, password: password))
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        switch httpResponse.statusCode {
        case 200...299:
            return try JSONDecoder().decode(LoginResponse.self, from: data)
        case 401:
            throw NSError(
                domain: "ApiService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "Ungültige Anmeldedaten"]
            )
        default:
            let responseText = String(data: data, encoding: .utf8) ?? "Unbekannter Serverfehler"
            throw NSError(
                domain: "ApiService",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(httpResponse.statusCode): \(responseText)"]
            )
        }
    }
    
    // MARK: - URLSessionDelegate (Self-Signed Certificate)
    nonisolated func urlSession(_ session: URLSession,
                                didReceive challenge: URLAuthenticationChallenge,
                                completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        
        print("🔐 Challenge erhalten: \(challenge.protectionSpace.authenticationMethod)")
        
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust else {
            print("❌ Kein ServerTrust")
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        
        guard let certURL = Bundle.main.url(forResource: "server", withExtension: "der"),
              let certData = try? Data(contentsOf: certURL),
              let localCert = SecCertificateCreateWithData(nil, certData as CFData) else {
            print("❌ Zertifikat konnte nicht geladen werden")
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        
        print("✅ Zertifikat geladen")
        
        SecTrustSetAnchorCertificates(serverTrust, [localCert] as CFArray)
        SecTrustSetAnchorCertificatesOnly(serverTrust, true)
        
        var error: CFError?
        let trusted = SecTrustEvaluateWithError(serverTrust, &error)
        
        print("🔍 Trusted: \(trusted), Error: \(String(describing: error))")
        
        if trusted {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
        } else {
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }
}
