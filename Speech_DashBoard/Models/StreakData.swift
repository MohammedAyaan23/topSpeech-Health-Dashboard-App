import Foundation

// MARK: - Practice Day Model
struct PracticeDay: Codable, Identifiable {
    let id: String          // "yyyy-MM-dd" formatted date string
    let date: Date
    var isPracticed: Bool
    var practiceTime: Date? // Time when practice was completed
    
    init(date: Date, isPracticed: Bool = false, practiceTime: Date? = nil) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        self.id = formatter.string(from: date)
        self.date = date
        self.isPracticed = isPracticed
        self.practiceTime = practiceTime
    }
}

// MARK: - Streak Freeze
struct StreakFreeze: Codable, Identifiable {
    let id: String
    let usedOnDate: Date?   // nil means available/unused
    let earnedOnDate: Date  // When this freeze was earned
    
    init(usedOnDate: Date?, earnedOnDate: Date) {
        self.id = UUID().uuidString
        self.usedOnDate = usedOnDate
        self.earnedOnDate = earnedOnDate
    }
    
    var isUsed: Bool {
        return usedOnDate != nil
    }
}

// MARK: - Milestone
struct Milestone: Codable, Identifiable {
    let id: Int             // Streak day count (7, 14, 30, 60, 90, etc.)
    let title: String
    let icon: String        // SF Symbol name
    let celebrationColor: String
    var isAchieved: Bool
    var achievedDate: Date?
}

// MARK: - Badge
struct Badge: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String        // SF Symbol name
    let color: String       // Hex color string
    var isEarned: Bool
    var earnedDate: Date?
}

// MARK: - User Stats (persisted snapshot)
struct UserStats: Codable {
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var totalPracticeDays: Int = 0
    var lastPracticeDate: Date?
    var streakFreezes: [StreakFreeze] = []
    var badges: [Badge] = []
    var practiceDays: [String: Bool] = [:]   // key = "yyyy-MM-dd", value = practiced?
    var practiceTimes: [String: Date] = [:]  // key = "yyyy-MM-dd", value = time completed
    var notificationHour: Int = 9            // 9 AM default
    var notificationMinute: Int = 0
    var notificationsEnabled: Bool = false
}
