//
//  CreateMeetingView.swift
//  ChatCo
//
//  Created by Sebastian on 23.04.26.
//

import SwiftUI

struct CreateMeetingView: View {
    let preselectedDate: Date
    let onCreate: (CreateMeetingRequest) async -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var title       = ""
    @State private var description = ""
    @State private var location    = ""
    @State private var startDate:  Date
    @State private var endDate:    Date
    @State private var attendeeQuery = ""
    @State private var selectedAttendees: [LDAPUser] = []
    @State private var searchResults:     [LDAPUser] = []

    private let service = ApiService()
    
    init(preselectedDate: Date, onCreate: @escaping (CreateMeetingRequest) async -> Void) {
        self.preselectedDate = preselectedDate
        self.onCreate        = onCreate
        _startDate = State(initialValue: preselectedDate)
        _endDate   = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: preselectedDate)!)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Titel *", text: $title)
                    TextField("Beschreibung", text: $description)
                    TextField("Ort", text: $location)
                }

                Section("Zeitraum") {
                    DatePicker("Start",  selection: $startDate)
                    DatePicker("Ende",   selection: $endDate)
                }

                Section("Teilnehmer") {
                    TextField("Name oder Username suchen…", text: $attendeeQuery)
                        .onChange(of: attendeeQuery) { _, newVal in
                            Task { await searchUsers(query: newVal) }
                        }

                    ForEach(searchResults) { user in
                        Button {
                            if !selectedAttendees.contains(where: { $0.id == user.id }) {
                                selectedAttendees.append(user)
                            }
                            attendeeQuery = ""
                            searchResults = []
                        } label: {
                            Label(user.displayName, systemImage: "person.badge.plus")
                        }
                    }

                    ForEach(selectedAttendees) { user in
                        Label(user.displayName, systemImage: "person.fill")
                    }
                    .onDelete { selectedAttendees.remove(atOffsets: $0) }
                }
            }
            .navigationTitle("Neuer Termin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        Task { await save() }
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }

    private func searchUsers(query: String) async {
        guard query.count >= 2 else { searchResults = []; return }
        searchResults = (try? await service.searchUsers(query: query)) ?? []
    }

    private func save() async {
        let request = CreateMeetingRequest(
            title:          title,
            description:    description.isEmpty ? nil : description,
            startDate:      startDate,
            endDate:        endDate,
            locationOrLink: location.isEmpty ? nil : location,
            attendees:      selectedAttendees.map(\.id)
        )
        await onCreate(request)
        dismiss()
    }
}
