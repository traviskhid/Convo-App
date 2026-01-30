//
//  CreateViewModel.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation
import SwiftUI

/// ViewModel for Create flow actions
class CreateViewModel: ObservableObject {
    @Published var postText: String = ""
    @Published var selectedImageSymbol: String? = nil
    @Published var isSubmitting: Bool = false
    
    var canSubmitPost: Bool {
        !postText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func submitPost(dataService: DataService, notificationManager: NotificationManager, dismiss: () -> Void) {
        let content = postText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { return }
        isSubmitting = true
        
        let post = Post(
            user: "You",
            profileImage: "person.fill",
            content: content,
            imageURL: selectedImageSymbol,
            likes: 0,
            comments: 0,
            timestamp: "now"
        )
        
        dataService.addPost(post)
        notificationManager.showInAppNotification(
            title: "✅ Posted",
            message: "Your post was added to the feed",
            type: .success
        )
        
        // Reset and dismiss
        postText = ""
        selectedImageSymbol = nil
        isSubmitting = false
        dismiss()
    }
    
    func addStory(dataService: DataService, notificationManager: NotificationManager) {
        // Simple effect: toggle hasNewStory for "You" or add one if missing
        if let index = dataService.stories.firstIndex(where: { $0.user == "You" }) {
            dataService.stories[index] = Story(
                user: dataService.stories[index].user,
                profileImage: dataService.stories[index].profileImage,
                isLive: dataService.stories[index].isLive,
                hasNewStory: true,
                viewedAt: nil
            )
        } else {
            dataService.stories.insert(Story(user: "You", profileImage: "person.fill", isLive: false, hasNewStory: true), at: 0)
        }
        notificationManager.showInAppNotification(
            title: "📸 Story Added",
            message: "Your story is now live",
            type: .success
        )
    }
    
    func goLive(notificationManager: NotificationManager) {
        notificationManager.showInAppNotification(
            title: "🔴 Live Started",
            message: "You're now live!",
            type: .info
        )
    }
}


