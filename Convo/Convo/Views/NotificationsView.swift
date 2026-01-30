//
//  NotificationsView.swift
//  Convo
//
//  Extracted by Assistant on 05/10/2025.
//

import SwiftUI

// MARK: - Simple Notification Settings
struct SimpleNotificationSettingsView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var dataService: DataService
    @State private var pushNotificationsEnabled = true
    @State private var inAppNotificationsEnabled = true
    @State private var soundEnabled = true
    @State private var badgeEnabled = true
    
    var body: some View {
        List {
            Section("Push Notifications") {
                Toggle("Enable Push Notifications", isOn: $pushNotificationsEnabled)
                    .onChange(of: pushNotificationsEnabled) { enabled in
                        if enabled {
                            notificationManager.requestNotificationPermission()
                        }
                    }
                
                Toggle("Sound", isOn: $soundEnabled)
                Toggle("Badge Count", isOn: $badgeEnabled)
            }
            
            Section("In-App Notifications") {
                Toggle("Show In-App Alerts", isOn: $inAppNotificationsEnabled)
                
                Button("Test Notification") {
                    notificationManager.showInAppNotification(
                        title: "🔔 Test Notification",
                        message: "This is a test notification to show how alerts work!",
                        type: .info
                    )
                }
                .foregroundColor(AppConstants.Colors.primary)
            }
            
            Section("Notification Counts") {
                HStack {
                    Text("Feed")
                    Spacer()
                    Text("\(dataService.notificationCounts["feed"] ?? 0)")
                        .foregroundColor(AppConstants.Colors.secondaryText)
                }
                
                HStack {
                    Text("Local")
                    Spacer()
                    Text("\(dataService.notificationCounts["local"] ?? 0)")
                        .foregroundColor(AppConstants.Colors.secondaryText)
                }
                
                HStack {
                    Text("Chats")
                    Spacer()
                    Text("\(dataService.notificationCounts["chats"] ?? 0)")
                        .foregroundColor(AppConstants.Colors.secondaryText)
                }
            }
            
            Section("Scheduled Notifications") {
                Button("Schedule Test Notification (5s)") {
                    notificationManager.scheduleLocalNotification(
                        title: "📱 Convo Alert",
                        body: "This is a scheduled notification from your app!",
                        timeInterval: 5
                    )
                    
                    notificationManager.showInAppNotification(
                        title: "⏰ Scheduled",
                        message: "Notification will appear in 5 seconds!",
                        type: .success
                    )
                }
                .foregroundColor(AppConstants.Colors.primary)
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
    }
}



