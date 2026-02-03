import Foundation
import UserNotifications
import UIKit

/// Manages local push-notification scheduling for daily practice reminders.
final class NotificationService {
    static let shared = NotificationService()
    
    private let requestIdentifier = "com.topspeech.dailyReminder"
    
    private init() {}
    
    // MARK: - Permission
    
    /// Requests notification permission from the OS.  Returns `true` if granted.
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            print("[NotificationService] Permission request failed: \(error)")
            return false
        }
    }
    
    /// Returns the current authorization status (synchronous snapshot).
    func currentAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Schedule / Cancel
    
    /// Schedules (or reschedules) the daily reminder at the given hour & minute.
    func scheduleDailyReminder(hour: Int, minute: Int) {
        // Cancel previous instance first
        cancelDailyReminder()
        
        let content = UNMutableNotificationContent()
        content.title = "TopSpeech – Practice Time 🎤"
        content.body = "Don't break your streak! A few minutes of practice makes a big difference."
        content.sound = .default
        content.badge = 1
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: requestIdentifier,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("[NotificationService] Failed to schedule notification: \(error)")
            }
        }
    }
    
    /// Removes the daily reminder entirely.
    func cancelDailyReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
    }
    
    /// Dismiss badge count once the user practices.
    func clearBadge() {
        if #available(iOS 17.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(0) { error in
                if let error = error {
                    print("Error setting badge: \(error)")
                }
            }
        } else {
            // Fallback for older versions
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
}
