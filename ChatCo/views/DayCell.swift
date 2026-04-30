//
//  DayCell.swift
//  ChatCo
//
//  Created by Sebastian on 23.04.26.
//

import SwiftUI

struct DayCell: View {
    let date:     Date
    let isToday:  Bool
    let isSelected: Bool
    let meetings: [Meeting]

    var body: some View {
        VStack(spacing: 4) {
            Text("\(Calendar.current.component(.day, from: date))")
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(isToday ? .white : isSelected ? .blue : .primary)
                .frame(width: 36, height: 36)
                .background(
                    Circle().fill(
                        isToday    ? Color.blue :
                        isSelected ? Color.blue.opacity(0.15) :
                                     Color.clear
                    )
                )

            // Bis zu 3 Punkt-Indikatoren für Meetings
            HStack(spacing: 2) {
                ForEach(meetings.prefix(3)) { _ in
                    Circle().fill(Color.blue).frame(width: 5, height: 5)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity, minHeight: 52)
    }
}
