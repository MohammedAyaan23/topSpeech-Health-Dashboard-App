import SwiftUI

struct CalendarView: View {
    @ObservedObject var vm: StreakViewModel
    
    @State private var displayedMonth: Date = {
        let cal = DateUtils.calendar
        let comps = cal.dateComponents([.year, .month], from: Date())
        return cal.date(from: comps)!
    }()
    
    private let calendar = DateUtils.calendar
    private let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    monthNavigator
                    calendarGrid
                    legendCard
                    streakInfoCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Theme.background)
            .navigationTitle("Practice History")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Month navigator
    private var monthNavigator: some View {
        HStack {
            navButton(direction: -1)
            Spacer()
            Text(monthFormatter.string(from: displayedMonth))
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            Spacer()
            // Only show forward arrow if the displayed month is before the current month
            let currentMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
            if displayedMonth < currentMonth {
                navButton(direction: 1)
            } else {
                Color.clear.frame(width: 36, height: 36)
            }
        }
    }
    
    private func navButton(direction: Int) -> some View {
        Button {
            if let next = calendar.date(byAdding: .month, value: direction, to: displayedMonth) {
                displayedMonth = next
            }
        } label: {
            Image(systemName: direction < 0 ? "chevron.left" : "chevron.right")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.primary)
                .frame(width: 36, height: 36)
                .background(Theme.cardBg)
                .cornerRadius(10)
                .shadow(color: Theme.cardShadow, radius: 4, x: 0, y: 1)
        }
    }
    
    // MARK: - Calendar Grid
    private var calendarGrid: some View {
        VStack(spacing: 0) {
            // Day-of-week headers
            let headers = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
            HStack(spacing: 0) {
                ForEach(headers, id: \.self) { h in
                    Text(h)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 8)
            
            // Weeks
            let weeks = weeksInMonth()
            ForEach(weeks, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(week, id: \.self) { optDate in
                        if let date = optDate {
                            dayCell(date)
                        } else {
                            Color.clear.frame(maxWidth: .infinity).aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    private func dayCell(_ date: Date) -> some View {
        let key    = DateUtils.dayKey(for: date)
        let done   = vm.practiceDays[key, default: false]
        let isToday = DateUtils.isToday(date)
        let isFuture = date > DateUtils.startOfToday
        
        let cellColor: Color
        if isFuture {
            cellColor = .clear
        } else if done {
            cellColor = Theme.success
        } else {
            cellColor = Theme.divider.opacity(0.5)
        }
        
        return VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(cellColor)
                    .frame(width: 34, height: 34)
                
                if isToday {
                    Circle()
                        .stroke(Theme.primary, lineWidth: 2.5)
                        .frame(width: 34, height: 34)
                }
                
                if done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(calendar.component(.day, from: date))")
                        .font(.system(size: 13, weight: isFuture ? .regular : .medium))
                        .foregroundColor(isFuture ? Theme.textSecondary.opacity(0.4) : Theme.textPrimary)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }
    
    // MARK: - Legend
    private var legendCard: some View {
        HStack(spacing: 20) {
            legendItem(color: Theme.success, label: "Practiced")
            legendItem(color: Theme.divider.opacity(0.5), label: "Missed")
            legendItem(color: .clear, label: "Future", border: true)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    private func legendItem(color: Color, label: String, border: Bool = false) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
                .overlay {
                    if border {
                        Circle().stroke(Theme.textSecondary.opacity(0.3), lineWidth: 1)
                    }
                }
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(Theme.textSecondary)
        }
    }
    
    // MARK: - Streak Info at bottom
    private var streakInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Streak Summary")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: 24) {
                summaryItem(label: "Current", value: "\(vm.currentStreak)", icon: "flame.fill", color: Theme.streakFire)
                summaryItem(label: "Best",    value: "\(vm.longestStreak)", icon: "trophy.fill", color: Theme.streakGold)
                summaryItem(label: "Total",   value: "\(vm.totalDays)",    icon: "checkmark.circle.fill", color: Theme.success)
            }
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    private func summaryItem(label: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Helpers
    
    /// Returns an array of weeks, each week being [Date?] (nil for padding).
    /// Week starts on Monday.
    private func weeksInMonth() -> [[Date?]] {
        let year  = calendar.component(.year,  from: displayedMonth)
        let month = calendar.component(.month, from: displayedMonth)
        
        guard let firstDay  = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
              let lastDay   = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstDay) else {
            return []
        }
        
        let totalDaysInMonth = calendar.component(.day, from: lastDay)
        
        // weekday of first day: 1=Sun … 7=Sat  → Mon-first offset
        let firstWeekday = calendar.component(.weekday, from: firstDay) // 1-based
        let mondayOffset = (firstWeekday == 1) ? 6 : (firstWeekday - 2) // Mon=0 … Sun=6
        
        var weeks: [[Date?]] = []
        var currentWeek: [Date?] = Array(repeating: nil, count: mondayOffset)
        
        for day in 1...totalDaysInMonth {
            let date = calendar.date(from: DateComponents(year: year, month: month, day: day))!
            currentWeek.append(date)
            if currentWeek.count == 7 {
                weeks.append(currentWeek)
                currentWeek = []
            }
        }
        // Pad the last week
        if !currentWeek.isEmpty {
            while currentWeek.count < 7 { currentWeek.append(nil) }
            weeks.append(currentWeek)
        }
        
        return weeks
    }
}

#Preview {
    CalendarView(vm: StreakViewModel())
}
