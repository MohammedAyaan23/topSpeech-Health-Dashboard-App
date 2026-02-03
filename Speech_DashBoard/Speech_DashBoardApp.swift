//
//  Speech_DashBoardApp.swift
//  Speech_DashBoard
//
//  Created by Mohammed Ayaan on 2/3/26.
//

import SwiftUI
import UserNotifications

@main
struct TopSpeechStreakApp: App {
    
    /// Set as the UNUserNotificationCenter delegate on launch so we can
    /// handle foreground notification display and badge clearing.
    init() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Notification Delegate
/// Singleton delegate that allows notifications to show while the app is in the foreground.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    private override init() { super.init() }
    
    /// Show the notification even when the app is in the foreground.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
    
    /// When the user taps the notification, clear the badge.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        NotificationService.shared.clearBadge()
        completionHandler()
    }
}
