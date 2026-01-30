//
//  NotificationCenterView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct AppNotificationCenterView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var selectedFilter: NotificationFilter = .all
    @State private var showSettings = false
    
    enum NotificationFilter: String, CaseIterable {
        case all = "All"
        case likes = "Likes"
        case comments = "Comments"
        case follows = "Follows"
        case live = "Live"
        case stories = "Stories"
    }
    
    var filteredNotifications: [InAppNotification] {
        let notifications = notificationManager.inAppNotifications
        
        switch selectedFilter {
        case .all:
            return notifications
        case .likes:
            return notifications.filter { $0.type == .like }
        case .comments:
            return notifications.filter { $0.type == .comment }
        case .follows:
            return notifications.filter { $0.type == .follow }
        case .live:
            return notifications.filter { $0.type == .live }
        case .stories:
            return notifications.filter { $0.type == .story }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(NotificationFilter.allCases, id: \.self) { filter in
                            FilterChip(
                                title: filter.rawValue,
                                isSelected: selectedFilter == filter,
                                action: {
                                    selectedFilter = filter
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                
                // Notifications List
                if filteredNotifications.isEmpty {
                    EmptyNotificationsView(filter: selectedFilter)
                } else {
                    List {
                        ForEach(filteredNotifications) { notification in
                            NotificationRow(notification: notification)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        }
                        .onDelete(perform: deleteNotifications)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        showSettings = true
                    }
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            NotificationSettingsView()
                .environmentObject(notificationManager)
        }
    }
    
    private func deleteNotifications(offsets: IndexSet) {
        for index in offsets {
            let notification = filteredNotifications[index]
            notificationManager.dismissNotification(notification.id)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.blue : Color(.systemGray5))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct NotificationRow: View {
    let notification: InAppNotification
    @EnvironmentObject var notificationManager: NotificationManager
    
    var body: some View {
        HStack(spacing: 12) {
            // Notification Icon
            ZStack {
                Circle()
                    .fill(notification.type.tintColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: notification.type.iconName)
                    .foregroundColor(notification.type.tintColor)
                    .font(.title3)
            }
            
            // Notification Content
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(notification.message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                Text(notification.timestamp, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: 8) {
                Button(action: {
                    // Handle notification action
                }) {
                    Image(systemName: "arrow.right.circle")
                        .foregroundColor(.blue)
                        .font(.title3)
                }
                
                Button(action: {
                    notificationManager.dismissNotification(notification.id)
                }) {
                    Image(systemName: "xmark.circle")
                        .foregroundColor(.gray)
                        .font(.title3)
                }
            }
        }
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

struct EmptyNotificationsView: View {
    let filter: AppNotificationCenterView.NotificationFilter
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "bell.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No \(filter.rawValue.lowercased()) notifications")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("We'll notify you when something new happens")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}



// MARK: - Scheduled Notifications

struct ScheduledNotificationView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var scheduledNotifications: [ScheduledNotification] = []
    
    var body: some View {
        NavigationView {
            List {
                Section("Scheduled Notifications") {
                    ForEach(scheduledNotifications) { notification in
                        ScheduledNotificationRow(notification: notification)
                    }
                }
                
                Section("Quick Actions") {
                    Button("Schedule Post Reminder") {
                        schedulePostReminder()
                    }
                    
                    Button("Schedule Story Reminder") {
                        scheduleStoryReminder()
                    }
                    
                    Button("Schedule Live Stream Alert") {
                        scheduleLiveStreamAlert()
                    }
                }
            }
            .navigationTitle("Scheduled")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            loadScheduledNotifications()
        }
    }
    
    private func loadScheduledNotifications() {
        // Load scheduled notifications from storage
        scheduledNotifications = [
            ScheduledNotification(
                id: UUID(),
                title: "Post Reminder",
                body: "Share your thoughts with your followers",
                scheduledTime: Date().addingTimeInterval(3600),
                isActive: true
            ),
            ScheduledNotification(
                id: UUID(),
                title: "Story Reminder",
                body: "Your story is about to expire",
                scheduledTime: Date().addingTimeInterval(7200),
                isActive: true
            )
        ]
    }
    
    private func schedulePostReminder() {
        notificationManager.schedulePostReminderNotification()
    }
    
    private func scheduleStoryReminder() {
        notificationManager.scheduleStoryExpiryNotification()
    }
    
    private func scheduleLiveStreamAlert() {
        let futureTime = Date().addingTimeInterval(1800) // 30 minutes from now
        notificationManager.scheduleLiveStreamNotification(
            title: "Your Live Stream",
            startTime: futureTime
        )
    }
}

struct ScheduledNotificationRow: View {
    let notification: ScheduledNotification
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(notification.title)
                    .font(.headline)
                
                Spacer()
                
                Toggle("", isOn: .constant(notification.isActive))
            }
            
            Text(notification.body)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("Scheduled for \(notification.scheduledTime, style: .time)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct ScheduledNotification: Identifiable {
    let id: UUID
    let title: String
    let body: String
    let scheduledTime: Date
    let isActive: Bool
}

struct AppNotificationCenterView_Previews: PreviewProvider {
    static var previews: some View {
        AppNotificationCenterView()
            .environmentObject(NotificationManager())
    }
}
