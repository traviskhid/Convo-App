//
//  PostView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Component for a single main feed post (Facebook/X/Threads).
struct PostView: View {
    @State var post: Post
    @State private var isLiked = false
    @State private var likeAnimationScale: CGFloat = 1.0
    @State private var heartColor: Color = .secondary
    @EnvironmentObject var notificationManager: NotificationManager
    let onLike: (Post) -> Void
    let onShare: (Post) -> Void
    let onComment: (Post) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: post.profileImage)
                    .resizable()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    .foregroundColor(AppConstants.Colors.primary)
                    .overlay(
                        Circle()
                            .stroke(AppConstants.Colors.primary.opacity(0.3), lineWidth: 2)
                    )
                
                VStack(alignment: .leading) {
                    Text(post.user)
                        .font(AppConstants.Typography.headline)
                    Text(post.timestamp)
                        .font(AppConstants.Typography.subheadline)
                        .foregroundColor(AppConstants.Colors.secondaryText)
                }
                Spacer()
                Image(systemName: "ellipsis")
                    .foregroundColor(AppConstants.Colors.secondaryText)
                    .hapticFeedback()
            }
            
            // Content
            Text(post.content)
                .font(AppConstants.Typography.body)
                .lineLimit(nil)
            
            if let imageName = post.imageURL {
                Image(systemName: imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 200)
                    .background(AppConstants.Colors.surface)
                    .cornerRadius(AppConstants.CornerRadius.md)
                    .clipped()
                    .onTapGesture {
                        // Image tap animation
                        withAnimation(.easeInOut(duration: AppConstants.AnimationDuration.fast)) {
                            // Could add image viewer here
                        }
                    }
            }
            
            // Actions (Likes/Comments - X/Threads/Instagram)
            Divider()
            HStack {
                Spacer()
                
                // Like Button with Animation
                Button { 
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isLiked.toggle()
                        likeAnimationScale = isLiked ? 1.3 : 1.0
                        heartColor = isLiked ? .red : AppConstants.Colors.secondaryText
                        
                        if isLiked {
                            post.likes += 1
                            onLike(post)
                        } else {
                            post.likes -= 1
                        }
                    }
                    
                    // Reset animation
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.easeOut(duration: AppConstants.AnimationDuration.fast)) {
                            likeAnimationScale = 1.0
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .foregroundColor(heartColor)
                            .scaleEffect(likeAnimationScale)
                        Text("\(post.likes)")
                            .foregroundColor(heartColor)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                Spacer()
                
                // Comment Button
                Button { 
                    onComment(post)
                } label: {
                    HStack {
                        Image(systemName: "message")
                        Text("\(post.comments)")
                    }
                }
                .buttonStyle(PlainButtonStyle())
                Spacer()
                
                // Share Button (WhatsApp/DM style)
                Button { 
                    onShare(post)
                } label: {
                    Image(systemName: "paperplane")
                }
                .buttonStyle(PlainButtonStyle())
                Spacer()
            }
            .font(.title3)
        }
        .padding(AppConstants.Spacing.md)
        .background(AppConstants.Colors.background)
        .cornerRadius(AppConstants.CornerRadius.lg)
        .shadow(
            color: AppConstants.Shadow.light.color,
            radius: AppConstants.Shadow.light.radius,
            x: AppConstants.Shadow.light.x,
            y: AppConstants.Shadow.light.y
        )
        .scaleEffect(1.0)
        .onTapGesture {
            // Subtle tap animation for the whole post
            withAnimation(.easeInOut(duration: AppConstants.AnimationDuration.fast)) {
                // Could add post detail view here
            }
        }
    }
}

