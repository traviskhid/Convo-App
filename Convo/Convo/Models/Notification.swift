//
//  Notification.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import Foundation
import SwiftUI

/// Represents an in-app notification
struct InAppNotification: Identifiable {
    let id: UUID
    let title: String
    let message: String
    let type: NotificationType
    let timestamp: Date
    
    init(id: UUID = UUID(), title: String, message: String, type: NotificationType, timestamp: Date = Date()) {
        self.id = id
        self.title = title
        self.message = message
        self.type = type
        self.timestamp = timestamp
    }
}

/// Types of notifications
enum NotificationType {
    case info, success, warning, error
    case like, comment, follow, live, story
    
    var tintColor: Color {
        switch self {
        case .info: return .blue
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        case .like: return .pink
        case .comment: return .purple
        case .follow: return .indigo
        case .live: return .red
        case .story: return .blue
        }
    }
    
    var iconName: String {
        switch self {
        case .info: return "info.circle.fill"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .error: return "xmark.circle.fill"
        case .like: return "heart.fill"
        case .comment: return "bubble.left.fill"
        case .follow: return "person.badge.plus"
        case .live: return "video.fill"
        case .story: return "camera.fill"
        }
    }
}

/// Notification settings
struct NotificationSettings: Codable {
    var pushNotificationsEnabled: Bool = true
    var inAppNotificationsEnabled: Bool = true
    var soundEnabled: Bool = true
    var badgeEnabled: Bool = true
    var feedNotifications: Bool = true
    var chatNotifications: Bool = true
    var localNotifications: Bool = true
    var likeNotifications: Bool = true
    var commentNotifications: Bool = true
    var followNotifications: Bool = true
    var liveNotifications: Bool = true
    var storyNotifications: Bool = true
    var postReminders: Bool = true
    var storyExpiryReminders: Bool = true
}

