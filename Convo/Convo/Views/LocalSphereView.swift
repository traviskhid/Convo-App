//
//  LocalSphereView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Local/Anonymous Sphere View (Jodel).
struct LocalSphereView: View {
    @EnvironmentObject var dataService: DataService
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    Image(systemName: "map.fill")
                        .foregroundColor(AppConstants.Colors.primary)
                    Text("Local Sphere: 021 Area")
                        .font(AppConstants.Typography.headline)
                    Spacer()
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .foregroundColor(AppConstants.Colors.secondaryText)
                        .hapticFeedback()
                }
                .padding(.horizontal)
                .padding(.top, AppConstants.Spacing.sm)
                
                ScrollView {
                    VStack(spacing: AppConstants.Spacing.md) {
                        ForEach(dataService.localSphere) { post in
                            LocalPostCard(post: post)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Local")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { 
                        print("Create Anonymous Post") 
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.title)
                            .foregroundColor(AppConstants.Colors.accent)
                    }
                    .hapticFeedback()
                }
            }
        }
    }
}

/// Component for a single local, anonymous post (Jodel).
struct LocalPostCard: View {
    @State var post: LocalPost
    @State private var upvoteScale: CGFloat = 1.0
    @State private var downvoteScale: CGFloat = 1.0
    @State private var cardScale: CGFloat = 1.0
    @State private var isUpvoted = false
    @State private var isDownvoted = false
    
    var body: some View {
        HStack(alignment: .top) {
            // Upvote Column with Animations
            VStack(spacing: AppConstants.Spacing.sm) {
                Button { 
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        if isDownvoted {
                            isDownvoted = false
                            post.upvotes += 1
                        }
                        isUpvoted.toggle()
                        upvoteScale = isUpvoted ? 1.4 : 1.0
                        
                        if isUpvoted {
                            post.upvotes += 1
                        } else {
                            post.upvotes -= 1
                        }
                        
                        // Haptic feedback
                        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                        impactFeedback.impactOccurred()
                    }
                    
                    // Reset animation
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.easeOut(duration: AppConstants.AnimationDuration.normal)) {
                            upvoteScale = 1.0
                        }
                    }
                } label: {
                    Image(systemName: "chevron.up")
                        .font(.title2)
                        .fontWeight(.bold)
                        .scaleEffect(upvoteScale)
                        .foregroundColor(isUpvoted ? .yellow : .white)
                        .shadow(color: isUpvoted ? .yellow.opacity(0.5) : .clear, radius: 4)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text("\(post.upvotes)")
                    .font(AppConstants.Typography.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .animation(.easeInOut(duration: AppConstants.AnimationDuration.fast), value: post.upvotes)
                
                Button { 
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        if isUpvoted {
                            isUpvoted = false
                            post.upvotes -= 1
                        }
                        isDownvoted.toggle()
                        downvoteScale = isDownvoted ? 1.4 : 1.0
                        
                        if !isDownvoted {
                            post.upvotes += 1
                        } else {
                            post.upvotes -= 1
                        }
                        
                        // Haptic feedback
                        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                        impactFeedback.impactOccurred()
                    }
                    
                    // Reset animation
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.easeOut(duration: AppConstants.AnimationDuration.normal)) {
                            downvoteScale = 1.0
                        }
                    }
                } label: {
                    Image(systemName: "chevron.down")
                        .font(.title2)
                        .fontWeight(.bold)
                        .scaleEffect(downvoteScale)
                        .foregroundColor(isDownvoted ? .orange : .white)
                        .shadow(color: isDownvoted ? .orange.opacity(0.5) : .clear, radius: 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.trailing, AppConstants.Spacing.md)
            
            // Content Column
            VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                Text(post.content)
                    .font(AppConstants.Typography.body)
                    .foregroundColor(.white)
                    .lineLimit(nil)
                
                HStack {
                    Text(post.isAnonymous ? "Anonymous User" : "Local User")
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("•")
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(post.distance)
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            Spacer()
        }
        .padding(AppConstants.Spacing.md)
        .background(post.color.opacity(0.9))
        .cornerRadius(AppConstants.CornerRadius.md)
        .scaleEffect(cardScale)
        .onTapGesture {
            // Card tap animation
            withAnimation(.easeInOut(duration: AppConstants.AnimationDuration.fast)) {
                cardScale = 0.98
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: AppConstants.AnimationDuration.fast)) {
                    cardScale = 1.0
                }
            }
        }
    }
}
