//
//  NotificationBadge.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Notification badge component for tab bar
struct NotificationBadge: View {
    let count: Int
    let tab: Int
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        if count > 0 {
            Text(count > 99 ? "99+" : "\(count)")
                .font(AppConstants.Typography.caption2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(minWidth: 16, minHeight: 16)
                .padding(.horizontal, count > 99 ? AppConstants.Spacing.xs : AppConstants.Spacing.sm)
                .background(
                    Circle()
                        .fill(AppConstants.Colors.error)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 1)
                        )
                )
                .scaleEffect(scale)
                .offset(x: 12, y: -8)
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: count)
                .onAppear {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        scale = 1.2
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            scale = 1.0
                        }
                    }
                }
        }
    }
}

/// In-app notification banner
struct InAppNotificationBanner: View {
    let notification: InAppNotification
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var offset: CGFloat = -200
    @State private var opacity: Double = 0
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // Icon
            Image(systemName: notification.type.icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
            
            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text(notification.title)
                    .font(AppConstants.Typography.headline)
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
                
                Text(notification.message)
                    .font(AppConstants.Typography.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Dismiss button
            Button(action: {
                withAnimation(.easeOut(duration: AppConstants.AnimationDuration.normal)) {
                    notificationManager.dismissNotification(notification.id)
                }
            }) {
                Image(systemName: "xmark")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(AppConstants.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.md)
                .fill(notification.type.color)
                .shadow(
                    color: notification.type.color.opacity(0.3),
                    radius: AppConstants.Shadow.medium.radius,
                    x: AppConstants.Shadow.medium.x,
                    y: AppConstants.Shadow.medium.y
                )
        )
        .padding(.horizontal)
        .offset(y: offset)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                offset = 0
                opacity = 1
            }
        }
        .onTapGesture {
            withAnimation(.easeOut(duration: AppConstants.AnimationDuration.normal)) {
                notificationManager.dismissNotification(notification.id)
            }
        }
    }
}

