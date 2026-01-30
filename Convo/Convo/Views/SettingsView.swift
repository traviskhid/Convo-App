//
//  SettingsView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var authService: AuthService
    @State private var showNotificationSettings = false
    @State private var showPrivacySettings = false
    @State private var showAbout = false
    
    var body: some View {
        NavigationView {
            List {
                // Profile Section
                Section {
                    HStack {
                        AsyncImage(url: URL(string: "https://via.placeholder.com/60")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authService.profile?.name ?? "User")
                                .font(.headline)
                            Text("@\(authService.profile?.username ?? "username")")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // Navigate to profile edit
                    }
                } header: {
                    Text("Profile")
                }
                
                // Notifications Section
                Section {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading) {
                            Text("Notifications")
                                .font(.headline)
                            Text("Manage your notification preferences")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showNotificationSettings = true
                    }
                    
                    HStack {
                        Image(systemName: "shield.fill")
                            .foregroundColor(.green)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading) {
                            Text("Privacy & Security")
                                .font(.headline)
                            Text("Control your privacy settings")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showPrivacySettings = true
                    }
                } header: {
                    Text("Preferences")
                }
                
                // Content Section
                Section {
                    HStack {
                        Image(systemName: "photo.fill")
                            .foregroundColor(.purple)
                            .frame(width: 24)
                        
                        Text("Saved Posts")
                            .font(.headline)
                        
                        Spacer()
                        
                        Text("12")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "bookmark.fill")
                            .foregroundColor(.orange)
                            .frame(width: 24)
                        
                        Text("Bookmarks")
                            .font(.headline)
                        
                        Spacer()
                        
                        Text("8")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.gray)
                            .frame(width: 24)
                        
                        Text("Recently Viewed")
                            .font(.headline)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Content")
                }
                
                // App Section
                Section {
                    HStack {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(.purple)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading) {
                            Text("Analytics")
                                .font(.headline)
                            Text("View your app usage statistics")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // Navigate to analytics dashboard
                    }
                    
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading) {
                            Text("About Convo")
                                .font(.headline)
                            Text("Version 1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showAbout = true
                    }
                    
                    HStack {
                        Image(systemName: "questionmark.circle.fill")
                            .foregroundColor(.green)
                            .frame(width: 24)
                        
                        Text("Help & Support")
                            .font(.headline)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .frame(width: 24)
                        
                        Text("Rate Convo")
                            .font(.headline)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("App")
                }
                
                // Account Section
                Section {
                    Button(action: {
                        authService.logout()
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.red)
                                .frame(width: 24)
                            
                            Text("Sign Out")
                                .font(.headline)
                                .foregroundColor(.red)
                            
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showNotificationSettings) {
            NotificationSettingsView()
                .environmentObject(notificationManager)
        }
        .sheet(isPresented: $showPrivacySettings) {
            PrivacySettingsView()
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
    }
}

struct NotificationSettingsView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Toggle("Push Notifications", isOn: $notificationManager.settings.pushNotificationsEnabled)
                    Toggle("In-App Notifications", isOn: $notificationManager.settings.inAppNotificationsEnabled)
                    Toggle("Sound", isOn: $notificationManager.settings.soundEnabled)
                    Toggle("Badge Count", isOn: $notificationManager.settings.badgeEnabled)
                } header: {
                    Text("General")
                } footer: {
                    Text("Control how you receive notifications")
                }
                
                Section {
                    Toggle("Likes", isOn: $notificationManager.settings.likeNotifications)
                    Toggle("Comments", isOn: $notificationManager.settings.commentNotifications)
                    Toggle("Follows", isOn: $notificationManager.settings.followNotifications)
                    Toggle("Live Streams", isOn: $notificationManager.settings.liveNotifications)
                    Toggle("Stories", isOn: $notificationManager.settings.storyNotifications)
                } header: {
                    Text("Notification Types")
                } footer: {
                    Text("Choose which activities you want to be notified about")
                }
                
                Section {
                    Toggle("Post Reminders", isOn: $notificationManager.settings.postReminders)
                    Toggle("Story Expiry", isOn: $notificationManager.settings.storyExpiryReminders)
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("Get reminded to post content and manage your stories")
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        notificationManager.updateSettings(notificationManager.settings)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PrivacySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Toggle("Private Account", isOn: .constant(false))
                    Toggle("Show Online Status", isOn: .constant(true))
                    Toggle("Allow Direct Messages", isOn: .constant(true))
                } header: {
                    Text("Account Privacy")
                } footer: {
                    Text("Control who can see your content and contact you")
                }
                
                Section {
                    Toggle("Location Services", isOn: .constant(false))
                    Toggle("Analytics", isOn: .constant(true))
                    Toggle("Personalized Ads", isOn: .constant(false))
                } header: {
                    Text("Data & Privacy")
                } footer: {
                    Text("Manage how your data is used")
                }
            }
            .navigationTitle("Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // App Icon
                Image(systemName: "message.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                VStack(spacing: 8) {
                    Text("Convo")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Version 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Text("Connect, share, and engage with your community through stories, live streams, and meaningful conversations.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 16) {
                    Button("Rate on App Store") {
                        // Open App Store rating
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    
                    Button("Privacy Policy") {
                        // Open privacy policy
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Terms of Service") {
                        // Open terms of service
                    }
                    .buttonStyle(.bordered)
                }
                
                Spacer()
                
                Text("© 2025 Convo. All rights reserved.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(NotificationManager())
            .environmentObject(AuthService())
    }
}
