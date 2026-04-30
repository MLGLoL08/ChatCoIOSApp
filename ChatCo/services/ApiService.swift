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
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest  = 10   // ← 10 Sekunden dann Fehler
        config.timeoutIntervalForResource = 30
        session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }

    // MARK: - Auth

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
            throw NSError(domain: "ApiService", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "Ungültige Anmeldedaten"])
        default:
            let text = String(data: data, encoding: .utf8) ?? "Unbekannter Serverfehler"
            throw NSError(domain: "ApiService", code: httpResponse.statusCode,
                          userInfo: [NSLocalizedDescriptionKey: "HTTP \(httpResponse.statusCode): \(text)"])
        }
    }

    // MARK: - Meetings

    func fetchMeetings(for month: Date) async throws -> [Meeting] {
        let (start, end) = month.monthBounds()
        let fmt = ISO8601DateFormatter()
        var components = URLComponents(string: "\(baseURL)/meetings")!
        components.queryItems = [
            URLQueryItem(name: "from",  value: fmt.string(from: start)),
            URLQueryItem(name: "until", value: fmt.string(from: end))
        ]
        let request = authorizedRequest(for: components.url!)
        let (data, _) = try await session.data(for: request)
        return try isoDecoder.decode([Meeting].self, from: data)
    }

    func createMeeting(_ meeting: CreateMeetingRequest) async throws -> Meeting {
        var request = authorizedRequest(for: URL(string: "\(baseURL)/meetings")!, method: "POST")
        request.httpBody = try isoEncoder.encode(meeting)
        let (data, _) = try await session.data(for: request)
        return try isoDecoder.decode(Meeting.self, from: data)
    }

    func deleteMeeting(id: Int) async throws {
        let request = authorizedRequest(for: URL(string: "\(baseURL)/meetings/\(id)")!, method: "DELETE")
        _ = try await session.data(for: request)
    }

    func searchUsers(query: String) async throws -> [LDAPUser] {
        var components = URLComponents(string: "\(baseURL)/users/search")!
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        let request = authorizedRequest(for: components.url!)
        let (data, _) = try await session.data(for: request)
        return try isoDecoder.decode([LDAPUser].self, from: data)
    }

    // MARK: - Private Helpers

    private let isoDecoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private let isoEncoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    // ← kein throws mehr, kein AuthManager-Zugriff aus nonisolated-Kontext
    private func authorizedRequest(for url: URL, method: String = "GET") -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        // Token wird synchron aus UserDefaults gelesen — kein Actor-Problem
        if let token = UserDefaults.standard.string(forKey: "auth_token") {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    // MARK: - URLSessionDelegate (Self-Signed Certificate)

    nonisolated func urlSession(_ session: URLSession,
                                didReceive challenge: URLAuthenticationChallenge,
                                completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        guard let certURL = Bundle.main.url(forResource: "server", withExtension: "der"),
              let certData = try? Data(contentsOf: certURL),
              let localCert = SecCertificateCreateWithData(nil, certData as CFData) else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        SecTrustSetAnchorCertificates(serverTrust, [localCert] as CFArray)
        SecTrustSetAnchorCertificatesOnly(serverTrust, true)
        var error: CFError?
        let trusted = SecTrustEvaluateWithError(serverTrust, &error)
        completionHandler(trusted ? .useCredential : .cancelAuthenticationChallenge,
                          trusted ? URLCredential(trust: serverTrust) : nil)
    }
}

// MARK: - Date Extension
extension Date {
    func monthBounds() -> (Date, Date) {
        let interval = Calendar.current.dateInterval(of: .month, for: self)!
        return (interval.start, interval.end)
    }
}
