//
//  CalendarViewModel.swift
//  ChatCo
//
//  Created by Sebastian on 23.04.26.
//

import Foundation
import Combine

@MainActor
class CalendarViewModel: ObservableObject {
    @Published var meetings:     [Meeting] = []
    @Published var isLoading:    Bool      = false
    @Published var errorMessage: String?   = nil

    private let service = ApiService()

    func loadMeetings(for month: Date) async {
        isLoading = true
        errorMessage = nil
        do {
            meetings = try await service.fetchMeetings(for: month)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func create(_ meeting: CreateMeetingRequest) async {
        do {
            let created = try await service.createMeeting(meeting)
            meetings.append(created)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ meeting: Meeting) async {
        do {
            try await service.deleteMeeting(id: meeting.id)  // id ist Int ✓
            meetings.removeAll { $0.id == meeting.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func meetings(on date: Date) -> [Meeting] {
        meetings.filter {
            Calendar.current.isDate($0.startDate, inSameDayAs: date)
        }
    }
}
