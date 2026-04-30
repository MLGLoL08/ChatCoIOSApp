//
//  DayDetailView.swift
//  ChatCo
//
//  Created by Sebastian on 23.04.26.
//

import SwiftUI

struct DayDetailView: View {
    let date:     Date
    let meetings: [Meeting]
    let onDelete: (Meeting) async -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if meetings.isEmpty {
                    Text("Keine Termine an diesem Tag.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(meetings) { meeting in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(meeting.title).font(.headline)
                            Text("\(meeting.startDate.formatted(date: .omitted, time: .shortened)) – \(meeting.endDate.formatted(date: .omitted, time: .shortened))")
                                .font(.caption).foregroundColor(.secondary)
                            if let loc = meeting.locationOrLink {    // ← richtig, passt zum Model
                                Label(loc, systemImage: "mappin").font(.caption)
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                Task { await onDelete(meeting) }
                            } label: {
                                Label("Löschen", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle(date.formatted(.dateTime.day().month().year()))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
    }
}
