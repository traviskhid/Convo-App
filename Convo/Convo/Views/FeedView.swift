//
//  FeedView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Main Feed View (Facebook/X/Threads + Instagram Stories Bar).
struct FeedView: View {
    @StateObject private var viewModel: FeedViewModel
    @EnvironmentObject var dataService: DataService
    @StateObject private var storyService = StoryService.shared
    
    @State private var showStoryCreator = false
    @State private var showDM = false
    
    init(dataService: DataService, notificationManager: NotificationManager) {
        self._viewModel = StateObject(wrappedValue: FeedViewModel(dataService: dataService, notificationManager: notificationManager))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // Pull-to-refresh indicator
                    if viewModel.isRefreshing {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Refreshing...")
                                .font(AppConstants.Typography.caption)
                                .foregroundColor(AppConstants.Colors.secondaryText)
                        }
                        .padding(.vertical, AppConstants.Spacing.md)
                        .transition(.opacity.combined(with: .scale))
                    }
                    
                    // Stories Bar (Instagram/Snapchat Feature)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AppConstants.Spacing.md) {
                            // My Story Button
                            Button(action: {
                                showStoryCreator = true
                            }) {
                                VStack {
                                    ZStack(alignment: .bottomTrailing) {
                                        Image(systemName: "person.crop.circle.fill")
                                            .resizable()
                                            .frame(width: 60, height: 60)
                                            .foregroundColor(.gray)
                                        
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundColor(.blue)
                                            .background(Color.white)
                                            .clipShape(Circle())
                                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                            .offset(x: 5, y: 5)
                                    }
                                    Text("Your Story")
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                }
                            }
                            
                            ForEach(dataService.stories) { story in
                                if story.user != "You" {
                                    StoryCircleView(story: story)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, AppConstants.Spacing.md)
                    }
                    
                    Divider()
                        .padding(.bottom, AppConstants.Spacing.md)
                    
                    // Main Feed Content (Facebook/X/Threads)
                    VStack(spacing: AppConstants.Spacing.md) {
                        ForEach(viewModel.posts) { post in
                            PostView(
                                post: post,
                                onLike: { viewModel.likePost($0) },
                                onShare: { viewModel.sharePost($0) },
                                onComment: { viewModel.commentOnPost($0) }
                            )
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.8)).combined(with: .offset(y: 20)),
                                removal: .opacity.combined(with: .scale(scale: 1.1))
                            ))
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .refreshable {
                await viewModel.refreshFeed()
            }
            .navigationTitle("Convo")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { 
                        showStoryCreator = true
                    } label: {
                        Image(systemName: "camera")
                            .foregroundColor(AppConstants.Colors.primary)
                    }
                    .hapticFeedback()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { 
                        showDM = true
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(AppConstants.Colors.primary)
                    }
                    .hapticFeedback()
                }
            }
            .sheet(isPresented: $showStoryCreator) {
                StoryCreatorView()
            }
            .sheet(isPresented: $showDM) {
                ChatListView()
                    .environmentObject(dataService)
            }
        }
        .animation(.easeInOut(duration: AppConstants.AnimationDuration.normal), value: viewModel.isRefreshing)
    }
}

