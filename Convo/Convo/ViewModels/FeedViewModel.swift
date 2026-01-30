//
//  FeedViewModel.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import Foundation
import SwiftUI

/// ViewModel for managing feed-related business logic
class FeedViewModel: ObservableObject {
    @Published var isRefreshing = false
    @Published var isLoading = false
    @Published var posts: [Post] = []
    
    private let dataService: DataService
    private let notificationManager: NotificationManager
    
    init(dataService: DataService, notificationManager: NotificationManager) {
        self.dataService = dataService
        self.notificationManager = notificationManager
        
        // Bind to data service
        dataService.$mainFeed
            .assign(to: &$posts)
    }
    
    func refreshFeed() async {
        isRefreshing = true
        
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
        
        // Add new mock post
        let newPost = Post(
            user: "NewUser_\(Int.random(in: 1...100))",
            profileImage: ["person.circle.fill", "person.crop.circle", "person.2.fill"].randomElement() ?? "person.circle.fill",
            content: "Just discovered this amazing app! The animations are so smooth! 🚀 #newuser #amazing",
            imageURL: ["photo.fill", "laptopcomputer", "camera.fill"].randomElement(),
            likes: Int.random(in: 1...50),
            comments: Int.random(in: 0...10),
            timestamp: "now"
        )
        
        await MainActor.run {
            dataService.addPost(newPost)
            isRefreshing = false
        }
    }
    
    func likePost(_ post: Post) {
        dataService.likePost(post.id)
        
        notificationManager.showInAppNotification(
            title: "❤️ Liked!",
            message: "You liked \(post.user)'s post",
            type: .success
        )
    }
    
    func sharePost(_ post: Post) {
        notificationManager.showInAppNotification(
            title: "📤 Shared!",
            message: "You shared \(post.user)'s post",
            type: .info
        )
    }
    
    func commentOnPost(_ post: Post) {
        notificationManager.showInAppNotification(
            title: "💬 Commented!",
            message: "You commented on \(post.user)'s post",
            type: .info
        )
    }
    
    func reportPost(_ post: Post) {
        notificationManager.showInAppNotification(
            title: "⚠️ Reported",
            message: "Post from \(post.user) has been reported",
            type: .warning
        )
    }
}

