import SwiftUI

// ← Wrapper damit Date als sheet(item:) verwendet werden kann
struct IdentifiableDate: Identifiable {
    let id = UUID()
    let date: Date
}

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()
    @State private var currentDate     = Date()
    @State private var selectedDate:   Date?           = nil
    @State private var showCreateSheet                 = false
    @State private var showDayDetail:  IdentifiableDate? = nil  // ← geändert

    private let columns  = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekDays = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                header

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(weekDays, id: \.self) { day in
                        Text(day)
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }

                    ForEach(calendarDays.indices, id: \.self) { index in
                        if let date = calendarDays[index] {
                            DayCell(
                                date:       date,
                                isToday:    Calendar.current.isDateInToday(date),
                                isSelected: selectedDate.map {
                                    Calendar.current.isDate($0, inSameDayAs: date)
                                } ?? false,
                                meetings:   viewModel.meetings(on: date)
                            )
                            .onTapGesture {
                                selectedDate  = date
                                showDayDetail = IdentifiableDate(date: date)  // ← geändert
                            }
                        } else {
                            Color.clear.frame(height: 52)
                        }
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Kalender")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task(id: currentDate) {
                await viewModel.loadMeetings(for: currentDate)
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateMeetingView(
                    preselectedDate: selectedDate ?? currentDate
                ) { request in
                    await viewModel.create(request)
                    // Fehler wird in viewModel.errorMessage gesetzt
                }
            }
            .sheet(item: $showDayDetail) { item in          // ← item statt date
                DayDetailView(
                    date:     item.date,                    // ← item.date
                    meetings: viewModel.meetings(on: item.date)
                ) { meeting in
                    await viewModel.delete(meeting)
                }
            }
            .overlay {
                if viewModel.isLoading { ProgressView() }
            }
            .alert("Fehler", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button { changeMonth(by: -1) } label: {
                Image(systemName: "chevron.left")
                    .font(.headline).foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray6)).clipShape(Circle())
            }
            Spacer()
            Text(monthYearString(from: currentDate))
                .font(.title2).fontWeight(.bold)
            Spacer()
            Button { changeMonth(by: 1) } label: {
                Image(systemName: "chevron.right")
                    .font(.headline).foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray6)).clipShape(Circle())
            }
        }
    }

    // MARK: - Helpers

    private var calendarDays: [Date?] {
        let calendar = Calendar.current
        let start    = currentDate.startOfMonth()
        let range    = calendar.range(of: .day, in: .month, for: currentDate) ?? 1..<31
        let weekday  = calendar.component(.weekday, from: start)
        let offset   = (weekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: start) {
                days.append(date)
            }
        }
        return days
    }

    private func monthYearString(from date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateFormat = "LLLL yyyy"
        return f.string(from: date).capitalized
    }

    private func changeMonth(by value: Int) {
        if let d = Calendar.current.date(byAdding: .month, value: value, to: currentDate) {
            currentDate = d
        }
    }
}

private extension Date {
    func startOfMonth() -> Date {
        let c = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: c) ?? self
    }
}
