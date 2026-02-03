import Foundation

/// Service responsible for persisting and retrieving user data via UserDefaults.
/// Encapsulates all serialization logic so ViewModels stay clean.
final class PersistenceService {
    static let shared = PersistenceService()
    private let statsKey = "com.topspeech.userStats"
    private let milestonesKey = "com.topspeech.milestones"
    
    private init() {}
    
    // MARK: - UserStats
    
    func saveStats(_ stats: UserStats) {
        do {
            let data = try JSONEncoder().encode(stats)
            UserDefaults.standard.set(data, forKey: statsKey)
        } catch {
            print("[PersistenceService] Failed to encode stats: \(error)")
        }
    }
    
    func loadStats() -> UserStats {
        guard let data = UserDefaults.standard.data(forKey: statsKey) else {
            return UserStats()
        }
        do {
            return try JSONDecoder().decode(UserStats.self, from: data)
        } catch {
            print("[PersistenceService] Failed to decode stats: \(error)")
            return UserStats()
        }
    }
    
    // MARK: - Milestones
    
    func saveMilestones(_ milestones: [Milestone]) {
        do {
            let data = try JSONEncoder().encode(milestones)
            UserDefaults.standard.set(data, forKey: milestonesKey)
        } catch {
            print("[PersistenceService] Failed to encode milestones: \(error)")
        }
    }
    
    func loadMilestones() -> [Milestone]? {
        guard let data = UserDefaults.standard.data(forKey: milestonesKey) else {
            return nil  // Signals "first launch – use defaults"
        }
        do {
            return try JSONDecoder().decode([Milestone].self, from: data)
        } catch {
            print("[PersistenceService] Failed to decode milestones: \(error)")
            return nil
        }
    }
    
    // MARK: - Reset (for testing / onboarding)
    
    func clearAll() {
        UserDefaults.standard.removeObject(forKey: statsKey)
        UserDefaults.standard.removeObject(forKey: milestonesKey)
    }
}
