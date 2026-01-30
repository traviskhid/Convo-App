//
//  ConvoApp.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI
import UserNotifications

@main
struct ConvoApp: App {
    @StateObject private var dataService = DataService()
    @StateObject private var notificationManager = NotificationManager()
    @StateObject private var authService = AuthService()
    @State private var showSplash = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if authService.isAuthenticated {
                    ContentView()
                        .environmentObject(dataService)
                        .environmentObject(notificationManager)
                        .environmentObject(authService)
                        .onAppear {
                            notificationManager.requestNotificationPermission()
                        }
                        .opacity(showSplash ? 0 : 1)
                } else {
                    LoginView(authService: authService)
                        .environmentObject(authService)
                        .opacity(showSplash ? 0 : 1)
                }
                if showSplash {
                    SplashView(isActive: $showSplash)
                        .transition(.opacity)
                }
            }
        }
    }
}
