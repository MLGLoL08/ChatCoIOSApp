//
//  Meeting.swift
//  ChatCo
//
//  Created by Sebastian on 23.04.26.
//

// Meeting.swift — kein @MainActor, nonisolated
import Foundation

struct Meeting: Identifiable, Codable, Sendable {
    let id: Int
    var title: String
    var description: String?
    var startDate: Date
    var endDate: Date
    var locationOrLink: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case startDate      = "start_at"
        case endDate        = "end_at"
        case locationOrLink = "location_or_link"
    }
}

struct CreateMeetingRequest: Codable, Sendable {
    var title: String
    var description: String?
    var startDate: Date
    var endDate: Date
    var locationOrLink: String?
    var attendees: [String]

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case startDate      = "start_at"
        case endDate        = "end_at"
        case locationOrLink = "location_or_link"
        case attendees
    }
}
