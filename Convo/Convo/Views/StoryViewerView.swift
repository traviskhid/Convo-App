//
//  StoryViewerView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct AppStoryViewerView: View {
    let story: Story
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            LinearGradient(
                colors: [.black, .gray],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: story.profileImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundColor(.white)
                    .padding()
                
                Text("Story from \(story.user)")
                    .font(AppConstants.Typography.title)
                    .foregroundColor(.white)
                
                if story.isLive {
                    Text("Live stream preview")
                        .foregroundColor(.white.opacity(0.8))
                } else {
                    Text(story.hasNewStory ? "New story" : "Viewed story")
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
            }
            .padding()
            
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.white)
                    .padding()
            }
        }
    }
}


