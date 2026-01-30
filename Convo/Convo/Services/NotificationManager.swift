//
//  NotificationManager.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI
import UserNotifications

/// Manages all notification-related functionality
class NotificationManager: ObservableObject {
    @Published var hasPermission = false
    @Published var inAppNotifications: [InAppNotification] = []
    @Published var settings = NotificationSettings()
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.hasPermission = granted
                if granted {
                    self.scheduleWelcomeNotification()
                }
            }
        }
    }
    
    func scheduleWelcomeNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Welcome to Convo! 🎉"
        content.body = "Your social media app is ready to go!"
        content.sound = settings.soundEnabled ? .default : nil
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: "welcome", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func showInAppNotification(title: String, message: String, type: NotificationType = .info) {
        guard settings.inAppNotificationsEnabled else { return }
        
        let notification = InAppNotification(
            title: title,
            message: message,
            type: type
        )
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            inAppNotifications.append(notification)
        }
        
        // Auto-dismiss after 4 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            self.dismissNotification(notification.id)
        }
    }
    
    func dismissNotification(_ id: UUID) {
        withAnimation(.easeOut(duration: 0.3)) {
            inAppNotifications.removeAll { $0.id == id }
        }
    }
    
    func scheduleLocalNotification(title: String, body: String, timeInterval: TimeInterval) {
        guard hasPermission && settings.pushNotificationsEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = settings.soundEnabled ? .default : nil
        content.badge = settings.badgeEnabled ? 1 : nil
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleRepeatingNotification(title: String, body: String, timeInterval: TimeInterval) {
        guard hasPermission && settings.pushNotificationsEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = settings.soundEnabled ? .default : nil
        content.badge = settings.badgeEnabled ? 1 : nil
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: true)
        let request = UNNotificationRequest(
            identifier: "repeating_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Enhanced Notification Features
    
    func schedulePostReminderNotification() {
        guard hasPermission && settings.pushNotificationsEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Share your thoughts! 💭"
        content.body = "Your followers are waiting for new content"
        content.sound = settings.soundEnabled ? .default : nil
        content.badge = settings.badgeEnabled ? 1 : nil
        
        // Schedule for tomorrow at 6 PM
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        let components = calendar.dateComponents([.year, .month, .day], from: tomorrow)
        var triggerComponents = DateComponents()
        triggerComponents.year = components.year
        triggerComponents.month = components.month
        triggerComponents.day = components.day
        triggerComponents.hour = 18
        triggerComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)
        let request = UNNotificationRequest(
            identifier: "post_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleLiveStreamNotification(title: String, startTime: Date) {
        guard hasPermission && settings.pushNotificationsEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🔴 Live Stream Starting!"
        content.body = "\(title) is going live now"
        content.sound = settings.soundEnabled ? .default : nil
        content.badge = settings.badgeEnabled ? 1 : nil
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: startTime), repeats: false)
        let request = UNNotificationRequest(
            identifier: "live_stream_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleStoryExpiryNotification() {
        guard hasPermission && settings.pushNotificationsEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Your story is about to expire 📸"
        content.body = "Add a new story to keep your followers engaged"
        content.sound = settings.soundEnabled ? .default : nil
        content.badge = settings.badgeEnabled ? 1 : nil
        
        // Schedule for 20 hours from now (stories expire in 24 hours)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 20 * 60 * 60, repeats: false)
        let request = UNNotificationRequest(
            identifier: "story_expiry",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func showLikeNotification(from user: String) {
        showInAppNotification(
            title: "❤️ New Like",
            message: "\(user) liked your post",
            type: .like
        )
    }
    
    func showCommentNotification(from user: String) {
        showInAppNotification(
            title: "💬 New Comment",
            message: "\(user) commented on your post",
            type: .comment
        )
    }
    
    func showFollowNotification(from user: String) {
        showInAppNotification(
            title: "👥 New Follower",
            message: "\(user) started following you",
            type: .follow
        )
    }
    
    func showLiveStreamNotification(from user: String) {
        showInAppNotification(
            title: "🔴 Live Stream",
            message: "\(user) is going live now",
            type: .live
        )
    }
    
    func showStoryNotification(from user: String) {
        showInAppNotification(
            title: "📸 New Story",
            message: "\(user) posted a new story",
            type: .story
        )
    }
    
    // MARK: - Notification Categories
    
    func setupNotificationCategories() {
        let likeAction = UNNotificationAction(
            identifier: "LIKE_ACTION",
            title: "❤️ Like",
            options: [.foreground]
        )
        
        let commentAction = UNNotificationAction(
            identifier: "COMMENT_ACTION",
            title: "💬 Comment",
            options: [.foreground]
        )
        
        let followAction = UNNotificationAction(
            identifier: "FOLLOW_ACTION",
            title: "👥 Follow",
            options: [.foreground]
        )
        
        let likeCategory = UNNotificationCategory(
            identifier: "LIKE_CATEGORY",
            actions: [likeAction, commentAction],
            intentIdentifiers: [],
            options: []
        )
        
        let followCategory = UNNotificationCategory(
            identifier: "FOLLOW_CATEGORY",
            actions: [followAction],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([likeCategory, followCategory])
    }
    
    // MARK: - Settings Management
    
    func updateSettings(_ newSettings: NotificationSettings) {
        settings = newSettings
        // Persist settings to UserDefaults
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: "notification_settings")
        }
    }
    
    func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: "notification_settings"),
           let decoded = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
            settings = decoded
        }
    }
}

