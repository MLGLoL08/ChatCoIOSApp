//
//  CalendarView.swift
//  ChatCo
//
//  Created by Sebastian on 21.04.26.
//

import SwiftUI

struct CalendarView: View {
    @State private var currentDate = Date()

    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekDays = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                header

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(weekDays, id: \.self) { day in
                        Text(day)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }

                    ForEach(calendarDays.indices, id: \.self) { index in
                        let day = calendarDays[index]

                        Group {
                            if let date = day {
                                VStack(spacing: 6) {
                                    Text("\(Calendar.current.component(.day, from: date))")
                                        .fontWeight(isToday(date) ? .bold : .regular)
                                        .foregroundColor(isToday(date) ? .white : .primary)
                                        .frame(width: 38, height: 38)
                                        .background(
                                            Circle()
                                                .fill(isToday(date) ? Color.blue : Color.clear)
                                        )

                                    Circle()
                                        .fill(hasEvent(date) ? Color.blue : Color.clear)
                                        .frame(width: 6, height: 6)
                                }
                                .frame(maxWidth: .infinity, minHeight: 52)
                            } else {
                                Color.clear
                                    .frame(height: 52)
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Kalender")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        HStack {
            Button {
                changeMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }

            Spacer()

            Text(monthYearString(from: currentDate))
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button {
                changeMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }
        }
    }

    private var calendarDays: [Date?] {
        let calendar = Calendar.current
        let startOfMonth = currentDate.startOfMonth()
        let range = calendar.range(of: .day, in: .month, for: currentDate) ?? 1..<31

        let weekday = calendar.component(.weekday, from: startOfMonth)
        let adjustedWeekday = (weekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: adjustedWeekday)

        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }

        return days
    }

    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: date).capitalized
    }

    private func changeMonth(by value: Int) {
        if let newDate = Calendar.current.date(byAdding: .month, value: value, to: currentDate) {
            currentDate = newDate
        }
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }

    private func hasEvent(_ date: Date) -> Bool {
        let eventDays = [1]
        let day = Calendar.current.component(.day, from: date)
        return eventDays.contains(day)
    }
}

private extension Date {
    func startOfMonth() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }
}

#Preview {
    CalendarView()
}
