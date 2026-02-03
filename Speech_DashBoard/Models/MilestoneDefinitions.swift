
import Foundation

// MARK: - Milestone Definitions
extension Milestone {
    static let all: [Milestone] = [
        Milestone(id: 3,   title: "First Steps",      icon: "figure.walk",        celebrationColor: "#4CAF50", isAchieved: false),
        Milestone(id: 7,   title: "One Week Wonder",  icon: "star.fill",          celebrationColor: "#FF9800", isAchieved: false),
        Milestone(id: 14,  title: "Two Week Champ",   icon: "flame",              celebrationColor: "#F44336", isAchieved: false),
        Milestone(id: 30,  title: "Monthly Master",   icon: "trophy.fill",        celebrationColor: "#9C27B0", isAchieved: false),
        Milestone(id: 60,  title: "Diamond Streak",   icon: "diamond.fill",       celebrationColor: "#2196F3", isAchieved: false),
        Milestone(id: 90,  title: "Platinum Voice",   icon: "medal.fill",         celebrationColor: "#607D8B", isAchieved: false),
        Milestone(id: 180, title: "Half Year Hero",   icon: "star.fill",         celebrationColor: "#FF5722", isAchieved: false),
        Milestone(id: 365, title: "Legend",           icon: "crown.fill",         celebrationColor: "#FFD700", isAchieved: false)
    ]
}

// MARK: - Badge Definitions
extension Badge {
    static let catalog: [Badge] = [
        Badge(id: "first_practice",    title: "First Practice",      description: "Complete your very first practice session",          icon: "play.circle.fill",          color: "#4CAF50", isEarned: false),
        Badge(id: "streak_3",          title: "Getting Started",     description: "Maintain a 3-day streak",                           icon: "figure.walk",               color: "#8BC34A", isEarned: false),
        Badge(id: "streak_7",          title: "Week Warrior",        description: "Maintain a 7-day streak",                           icon: "star.fill",                 color: "#FF9800", isEarned: false),
        Badge(id: "streak_30",         title: "Monthly Master",      description: "Maintain a 30-day streak",                          icon: "trophy.fill",               color: "#9C27B0", isEarned: false),
        Badge(id: "streak_100",        title: "Century",             description: "Maintain a 100-day streak",                         icon: "number.circle.fill",           color: "#FF5722", isEarned: false),
        Badge(id: "freeze_used",       title: "Strategic Pauser",    description: "Use a streak freeze for the first time",           icon: "snowflake",                 color: "#2196F3", isEarned: false),
        Badge(id: "early_bird",        title: "Early Bird",          description: "Complete a practice before 8:00 AM",                icon: "sun.and.horizon",           color: "#FFC107", isEarned: false),
        Badge(id: "night_owl",         title: "Night Owl",           description: "Complete a practice after 9:00 PM",                icon: "moon.stars.fill",           color: "#3F51B5", isEarned: false),
        Badge(id: "weekend_warrior",   title: "Weekend Warrior",     description: "Practice on both Saturday and Sunday",             icon: "calendar.badge.plus",       color: "#E91E63", isEarned: false),
        Badge(id: "total_10",          title: "10 Sessions",         description: "Complete 10 total practice sessions",              icon: "10.circle.fill",            color: "#00BCD4", isEarned: false),
        Badge(id: "total_50",          title: "50 Sessions",         description: "Complete 50 total practice sessions",              icon: "50.circle.fill",            color: "#009688", isEarned: false),
        Badge(id: "total_100",         title: "100 Sessions",        description: "Complete 100 total practice sessions",             icon: "100.circle.fill",           color: "#26A69A", isEarned: false)
    ]
}
