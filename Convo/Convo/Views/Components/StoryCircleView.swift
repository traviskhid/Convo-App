//
//  StoryCircleView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Component for an ephemeral Story icon (Instagram/Snapchat).
struct StoryCircleView: View {
    let story: Story
    var isMyStory: Bool { story.user == "You" }
    @State private var scale: CGFloat = 1.0
    @State private var showViewer = false
    @State private var showLive = false
    
    var body: some View {
        VStack {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .stroke(
                        isMyStory ? AppConstants.Colors.secondaryText : 
                        story.hasNewStory ? AppConstants.Colors.primary : AppConstants.Colors.secondaryText,
                        lineWidth: isMyStory ? 2 : story.hasNewStory ? 4 : 2
                    )
                    .frame(width: 60, height: 60)
                    .overlay {
                        Image(systemName: story.profileImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            .scaleEffect(scale)
                    }
                    .onTapGesture {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            scale = 0.9
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                scale = 1.0
                            }
                        }
                        if story.isLive {
                            showLive = true
                        } else {
                            showViewer = true
                        }
                    }

                if story.isLive {
                    Text("LIVE")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .background(AppConstants.Colors.error)
                        .cornerRadius(AppConstants.CornerRadius.sm)
                } else if isMyStory {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppConstants.Colors.primary)
                        .background(.white)
                        .clipShape(Circle())
                        .offset(x: 5, y: 5)
                } else if story.hasNewStory {
                    Circle()
                        .fill(AppConstants.Colors.primary)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(.white, lineWidth: 2)
                        )
                        .offset(x: 5, y: 5)
                        .pulse()
                }
            }
            Text(story.user)
                .font(AppConstants.Typography.caption)
                .lineLimit(1)
                .foregroundColor(AppConstants.Colors.text)
        }
        .padding(.horizontal, AppConstants.Spacing.xs)
        .sheet(isPresented: $showViewer) {
            AppStoryViewerView(story: story)
        }
        .sheet(isPresented: $showLive) {
            LiveView()
        }
    }
}

