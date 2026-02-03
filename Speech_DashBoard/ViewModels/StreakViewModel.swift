import Foundation
import SwiftUI
import Combine

/// Central ViewModel that owns **all** streak state.
/// Views observe `@Published` properties; mutation flows through explicit methods.
@MainActor
final class StreakViewModel: ObservableObject {
    
    // MARK: - Published State
    @Published private(set) var currentStreak:   Int = 0
    @Published private(set) var longestStreak:   Int = 0
    @Published private(set) var totalDays:       Int = 0
    @Published private(set) var practicedToday:  Bool = false
    @Published private(set) var practiceDays:    [String: Bool] = [:]   // "yyyy-MM-dd" → practiced?
    @Published private(set) var practiceTimes:   [String: Date] = [:]
    @Published private(set) var availableFreezes: Int = 0
    @Published private(set) var usedFreezes:     [StreakFreeze] = []
    @Published private(set) var milestones:      [Milestone] = []
    @Published private(set) var badges:          [Badge] = []
    
    // Notification
    @Published var notificationsEnabled: Bool = false
    @Published var notificationHour:    Int = 9
    @Published var notificationMinute:  Int = 0
    
    // UI triggers
    @Published var showCelebration:     Bool = false
    @Published var celebrationMilestone: Milestone?
    @Published var showNewBadge:        Bool = false
    @Published var newlyEarnedBadge:    Badge?
    @Published var showPracticeModal:   Bool = false
    
    // MARK: - Freeze earning rules
    /// One freeze is earned every 7 consecutive practice days; max 2 banked.
    private static let freezeEarnInterval = 7
    private static let maxFreezes         = 2
    
    // MARK: - Init
    init() {
        loadFromDisk()
        recalculate()
    }
    
    // MARK: - Practice
    
    /// Marks today as practiced (idempotent).
    func markTodayPracticed() {
        let key = DateUtils.todayKey
        guard !practiceDays[key, default: false] else { return }   // already done
        
        practiceDays[key] = true
        practiceTimes[key] = Date()
        practicedToday = true
        totalDays += 1
        
        recalculate()
        checkBadges()
        saveToDisk()
        
        NotificationService.shared.clearBadge()
    }
    
    // MARK: - Streak Freeze
    
    /// Uses one available freeze to protect the streak for today (or yesterday if missed).
    /// Returns `false` when no freezes are available.
    @discardableResult
    func useFreeze() -> Bool {
        guard availableFreezes > 0 else { return false }
        
        // Determine which day to protect: prefer yesterday if not practiced; else today.
        let targetKey: String
        if !practiceDays[DateUtils.yesterdayKey, default: false] {
            targetKey = DateUtils.yesterdayKey
        } else {
            targetKey = DateUtils.todayKey
        }
        
        // Mark as practiced via freeze
        practiceDays[targetKey] = true
        availableFreezes -= 1
        usedFreezes.append(StreakFreeze(usedOnDate: Date(), earnedOnDate: Date()))
        
        if targetKey == DateUtils.todayKey {
            practicedToday = true
        }
        
        recalculate()
        checkBadges()
        saveToDisk()
        return true
    }
    
    // MARK: - Recalculate streak & longest
    
    /// Walks backwards from today counting consecutive practiced days.
    /// Also awards freezes if thresholds are hit.
    func recalculate() {
        var streak = 0
        var day = 0   // 0 = today
        
        while true {
            let key = DateUtils.dayKey(for: DateUtils.dateOffset(days: -day))
            if practiceDays[key, default: false] {
                streak += 1
                day += 1
            } else {
                break
            }
        }
        
        currentStreak = streak
        if streak > longestStreak { longestStreak = streak }
        practicedToday = practiceDays[DateUtils.todayKey, default: false]
        
        // Award freezes: 1 per every `freezeEarnInterval` days in current streak
        let earnedTotal = streak / StreakViewModel.freezeEarnInterval
        let usedCount  = usedFreezes.count
        let banked     = max(0, earnedTotal - usedCount)
        availableFreezes = min(banked, StreakViewModel.maxFreezes)
        
        // Check milestones
        checkMilestones()
    }
    
    // MARK: - Milestones
    
    private func checkMilestones() {
        for i in milestones.indices {
            if !milestones[i].isAchieved && currentStreak >= milestones[i].id {
                milestones[i].isAchieved = true
                milestones[i].achievedDate = Date()
                
                // Trigger celebration UI
                celebrationMilestone = milestones[i]
                showCelebration = true
            }
        }
    }
    
    // MARK: - Badges
    
    private func checkBadges() {
        for i in badges.indices {
            guard !badges[i].isEarned else { continue }
            
            switch badges[i].id {
            case "first_practice":
                if totalDays >= 1 { awardBadge(at: i) }
            case "streak_3":
                if currentStreak >= 3  { awardBadge(at: i) }
            case "streak_7":
                if currentStreak >= 7  { awardBadge(at: i) }
            case "streak_30":
                if currentStreak >= 30 { awardBadge(at: i) }
            case "streak_100":
                if currentStreak >= 100 { awardBadge(at: i) }
            case "freeze_used":
                if !usedFreezes.isEmpty { awardBadge(at: i) }
            case "early_bird":
                // Practice before 8 AM today
                if let time = practiceTimes[DateUtils.todayKey] {
                    let hour = DateUtils.calendar.component(.hour, from: time)
                    if hour < 8 { awardBadge(at: i) }
                }
            case "night_owl":
                if let time = practiceTimes[DateUtils.todayKey] {
                    let hour = DateUtils.calendar.component(.hour, from: time)
                    if hour >= 21 { awardBadge(at: i) }
                }
            case "weekend_warrior":
                // Both Sat & Sun of *this* week practiced
                let week = DateUtils.currentWeekDates()   // Mon(0)…Sun(6)
                let satKey = DateUtils.dayKey(for: week[5])
                let sunKey = DateUtils.dayKey(for: week[6])
                if practiceDays[satKey, default: false] && practiceDays[sunKey, default: false] {
                    awardBadge(at: i)
                }
            case "total_10":
                if totalDays >= 10  { awardBadge(at: i) }
            case "total_50":
                if totalDays >= 50  { awardBadge(at: i) }
            case "total_100":
                if totalDays >= 100 { awardBadge(at: i) }
            default:
                break
            }
        }
    }
    
    private func awardBadge(at index: Int) {
        badges[index].isEarned = true
        badges[index].earnedDate = Date()
        newlyEarnedBadge = badges[index]
        showNewBadge = true
    }
    
    // MARK: - Notifications
    
    func toggleNotifications() {
        Task {
            if !notificationsEnabled {
                let granted = await NotificationService.shared.requestPermission()
                if granted {
                    notificationsEnabled = true
                    NotificationService.shared.scheduleDailyReminder(hour: notificationHour, minute: notificationMinute)
                }
            } else {
                notificationsEnabled = false
                NotificationService.shared.cancelDailyReminder()
            }
            saveToDisk()
        }
    }
    
    func updateNotificationTime(hour: Int, minute: Int) {
        notificationHour = hour
        notificationMinute = minute
        if notificationsEnabled {
            NotificationService.shared.scheduleDailyReminder(hour: hour, minute: minute)
        }
        saveToDisk()
    }
    
    // MARK: - Persistence
    
    private func saveToDisk() {
        var stats = UserStats()
        stats.currentStreak         = currentStreak
        stats.longestStreak         = longestStreak
        stats.totalPracticeDays     = totalDays
        stats.lastPracticeDate      = practiceTimes[DateUtils.todayKey]
        stats.streakFreezes         = usedFreezes
        stats.badges                = badges
        stats.practiceDays          = practiceDays
        stats.practiceTimes         = practiceTimes
        stats.notificationHour      = notificationHour
        stats.notificationMinute    = notificationMinute
        stats.notificationsEnabled  = notificationsEnabled
        
        PersistenceService.shared.saveStats(stats)
        PersistenceService.shared.saveMilestones(milestones)
    }
    
    private func loadFromDisk() {
        let stats = PersistenceService.shared.loadStats()
        
        currentStreak         = stats.currentStreak
        longestStreak         = stats.longestStreak
        totalDays             = stats.totalPracticeDays
        usedFreezes           = stats.streakFreezes
        practiceDays          = stats.practiceDays
        practiceTimes         = stats.practiceTimes
        notificationHour      = stats.notificationHour
        notificationMinute    = stats.notificationMinute
        notificationsEnabled  = stats.notificationsEnabled
        practicedToday        = practiceDays[DateUtils.todayKey, default: false]
        
        // Badges – merge persisted state onto catalog
        badges = Badge.catalog.map { template in
            if let saved = stats.badges.first(where: { $0.id == template.id }) {
                return saved
            }
            return template
        }
        
        // Milestones
        if let saved = PersistenceService.shared.loadMilestones() {
            milestones = saved
        } else {
            milestones = Milestone.all
        }
    }
    
    // MARK: - Stats helpers (read-only)
    
    /// Average streak length across all identified streaks in history.
    var averageStreakLength: Double {
        var streaks: [Int] = []
        var current = 0
        let sorted = practiceDays.keys.sorted()
        for key in sorted {
            if practiceDays[key, default: false] {
                current += 1
            } else {
                if current > 0 { streaks.append(current) }
                current = 0
            }
        }
        if current > 0 { streaks.append(current) }
        guard !streaks.isEmpty else { return 0 }
        return Double(streaks.reduce(0, +)) / Double(streaks.count)
    }
    
    /// Day-of-week (1=Sun…7=Sat) with the most practice days.
    var bestPracticeDay: String {
        let weekdayNames = ["", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var counts = [Int](repeating: 0, count: 8)
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        
        for (key, practiced) in practiceDays where practiced {
            if let date = formatter.date(from: key) {
                let wd = DateUtils.weekday(for: date)
                counts[wd] += 1
            }
        }
        
        let maxIdx = counts.indices.max(by: { counts[$0] < counts[$1] }) ?? 1
        return weekdayNames[maxIdx]
    }
    
    // MARK: - Debug / Reset
    
    /// Wipes everything and re-initialises from catalog defaults.
    func resetAllData() {
        practiceDays    = [:]
        practiceTimes   = [:]
        usedFreezes     = []
        currentStreak   = 0
        longestStreak   = 0
        totalDays       = 0
        practicedToday  = false
        availableFreezes = 0
        milestones      = Milestone.all
        badges          = Badge.catalog
        PersistenceService.shared.clearAll()
    }
}
