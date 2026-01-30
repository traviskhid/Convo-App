//
//  ProfileView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Profile View with animations
struct ProfileView: View {
    @State private var profileScale: CGFloat = 1.0
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var notificationManager: NotificationManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // Profile Header
                    VStack {
                        Circle()
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [AppConstants.Colors.primary, AppConstants.Colors.secondary]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 100, height: 100)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            )
                            .scaleEffect(profileScale)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                                    profileScale = 1.1
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                                        profileScale = 1.0
                                    }
                                }
                            }
                        
                        Text(authService.profile?.name.isEmpty == false ? authService.profile?.name ?? "Your Profile" : "Your Profile")
                            .font(AppConstants.Typography.title)
                            .fontWeight(.semibold)
                        
                        Text(authService.profile?.username.isEmpty == false ? "@\(authService.profile?.username ?? "username")" : (authService.currentUserEmail ?? "@username"))
                            .font(AppConstants.Typography.subheadline)
                            .foregroundColor(AppConstants.Colors.secondaryText)
                    }
                    .padding()
                    
                    // Settings Options
                    VStack(spacing: AppConstants.Spacing.md) {
                        NavigationLink(destination: AppNotificationCenterView()) {
                            SettingsRow(title: "Notifications", icon: "bell")
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        NavigationLink(destination: EditProfileView().environmentObject(authService)) {
                            SettingsRow(title: "Edit Profile", icon: "gear")
                        }
                        
                        NavigationLink(destination: SettingsView().environmentObject(notificationManager).environmentObject(authService)) {
                            SettingsRow(title: "Settings", icon: "slider.horizontal.3")
                        }
                        
                        SettingsRow(title: "Privacy", icon: "lock.shield")
                        SettingsRow(title: "Help & Support", icon: "questionmark.circle")
                        Button {
                            authService.logout()
                        } label: {
                            HStack {
                                Image(systemName: "arrow.backward.circle.fill")
                                    .foregroundColor(.red)
                                Text("Log Out")
                                    .foregroundColor(.red)
                                Spacer()
                            }
                            .padding()
                            .background(AppConstants.Colors.surface)
                            .cornerRadius(AppConstants.CornerRadius.md)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
            }
            .navigationTitle("Profile")
        }
    }
}

struct SettingsRow: View {
    let title: String
    let icon: String
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            print("Tapped \(title)")
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(AppConstants.Colors.primary)
                    .frame(width: 30)
                
                Text(title)
                    .font(AppConstants.Typography.body)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppConstants.Colors.secondaryText)
            }
            .padding()
            .background(AppConstants.Colors.surface)
            .cornerRadius(AppConstants.CornerRadius.md)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: AppConstants.AnimationDuration.fast), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}
