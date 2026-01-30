//
//  ContentView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// The main container view that holds the Tab Bar (all apps combined).
struct ContentView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var dataService: DataService
    
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                // Tab 1: Feed (Facebook/X/Threads)
                FeedView(dataService: dataService, notificationManager: notificationManager)
                    .tabItem {
                        ZStack {
                            Label("Feed", systemImage: "house.fill")
                            NotificationBadge(count: dataService.notificationCounts["feed"] ?? 0, tab: 0)
                        }
                    }
                    .tag(0)
                
                // Tab 2: Search
                SearchView()
                    .tabItem {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                    .tag(1)
                
                // Tab 3: Local Sphere (Jodel)
                LocalSphereView()
                    .tabItem {
                        ZStack {
                            Label("Local", systemImage: "pin.fill")
                            NotificationBadge(count: dataService.notificationCounts["local"] ?? 0, tab: 2)
                        }
                    }
                    .tag(2)
                
                // Tab 4: Create (Instagram/Snapchat Action)
                CreateView()
                    .tabItem {
                        Label("Create", systemImage: "plus.square")
                    }
                    .tag(3)
                
                // Tab 5: Chats (WhatsApp)
                ChatListView()
                    .tabItem {
                        ZStack {
                            Label("Chats", systemImage: "message.fill")
                            NotificationBadge(count: dataService.notificationCounts["chats"] ?? 0, tab: 4)
                        }
                    }
                    .tag(4)
                
                // Tab 6: Profile/Settings
                ProfileView()
                    .tabItem {
                        ZStack {
                            Label("Profile", systemImage: "person.circle.fill")
                            NotificationBadge(count: dataService.notificationCounts["profile"] ?? 0, tab: 5)
                        }
                    }
                    .tag(5)
            }
            .accentColor(AppConstants.Colors.primary)
            .animation(.easeInOut(duration: AppConstants.AnimationDuration.normal), value: selectedTab)
            .onChange(of: selectedTab) { newTab in
                // Haptic feedback for tab changes
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
                
                // Clear notification count when tab is selected
                clearNotificationCount(for: newTab)
                
                // Show notification when switching to different tabs
                showTabSwitchNotification(for: newTab)
            }
            
            // In-App Notification Banner
            VStack {
                ForEach(notificationManager.inAppNotifications) { notification in
                    InAppNotificationBanner(notification: notification)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                }
                Spacer()
            }
            .zIndex(1)
        }
    }
    
    private func clearNotificationCount(for tab: Int) {
        let tabKeys = ["feed", "", "local", "", "chats", "profile"]
        let key = tabKeys[tab]
        if !key.isEmpty && dataService.notificationCounts[key] ?? 0 > 0 {
            withAnimation(.easeOut(duration: AppConstants.AnimationDuration.normal)) {
                dataService.clearNotificationCount(for: key)
            }
        }
    }
    
    private func showTabSwitchNotification(for tab: Int) {
        let tabNames = ["Feed", "Search", "Local", "Create", "Chats", "Profile"]
        let messages = [
            "📱 Check out the latest posts!",
            "🔍 Find what you're looking for!",
            "📍 Discover what's happening nearby!",
            "✨ Ready to create something amazing?",
            "💬 New messages waiting for you!",
            "👤 Manage your profile settings!"
        ]
        
        notificationManager.showInAppNotification(
            title: "Switched to \(tabNames[tab])",
            message: messages[tab],
            type: .info
        )
    }
}