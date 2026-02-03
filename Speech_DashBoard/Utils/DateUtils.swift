import Foundation

/// Thin wrapper around Calendar so that all date logic uses one source of truth.
enum DateUtils {
    static let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone.current
        return cal
    }()
    
    // MARK: - Day Keys
    
    /// Returns "yyyy-MM-dd" string for a given date.
    static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        return formatter.string(from: date)
    }
    
    /// Returns today's day-key.
    static var todayKey: String {
        dayKey(for: Date())
    }
    
    /// Returns yesterday's day-key.
    static var yesterdayKey: String {
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) else {
            return ""
        }
        return dayKey(for: yesterday)
    }
    
    // MARK: - Comparison helpers
    
    /// True when two dates fall on the same calendar day.
    static func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        calendar.isDate(date1, inSameDayAs: date2)
    }
    
    /// True when `date` is yesterday.
    static func isYesterday(_ date: Date) -> Bool {
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) else {
            return false
        }
        return isSameDay(date, yesterday)
    }
    
    /// True when `date` is today.
    static func isToday(_ date: Date) -> Bool {
        isSameDay(date, Date())
    }
    
    // MARK: - Offset helpers
    
    /// Returns the date that is `days` from today (negative = past).
    static func dateOffset(days: Int) -> Date {
        calendar.date(byAdding: .day, value: days, to: startOfToday)!
    }
    
    /// Midnight of today.
    static var startOfToday: Date {
        calendar.startOfDay(for: Date())
    }
    
    /// Day-of-week as an Int: 1 = Sunday … 7 = Saturday (Calendar default).
    static func weekday(for date: Date) -> Int {
        calendar.component(.weekday, from: date)
    }
    
    /// Returns an array of dates for the current week (Mon – Sun).
    static func currentWeekDates() -> [Date] {
        // .weekday: 1=Sun, 2=Mon … 7=Sat  → we want Mon-first
        let todayWeekday = calendar.component(.weekday, from: startOfToday) // 1-based
        // Offset so Monday = 0
        let mondayOffset = (todayWeekday == 1) ? -6 : (2 - todayWeekday)
        let monday = calendar.date(byAdding: .day, value: mondayOffset, to: startOfToday)!
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }
    
    /// Returns an array of dates for the last N days ending today.
    static func lastNDays(_ n: Int) -> [Date] {
        (0..<n).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: startOfToday) }
    }
}
