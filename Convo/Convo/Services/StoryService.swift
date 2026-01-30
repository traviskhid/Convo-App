//
//  StoryService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation
import SwiftUI

/// Service for managing stories (Instagram/Snapchat style)
final class StoryService: ObservableObject {
    @Published var stories: [Story] = []
    @Published var myStories: [Story] = []
    
    private let persistenceService = PersistenceService.shared
    private let storyExpirationHours: TimeInterval = 24
    
    static let shared = StoryService()
    
    private init() {
        loadStories()
        startExpirationTimer()
    }
    
    // MARK: - Story Management
    
    func createStory(user: String, imageURL: String, text: String? = nil) -> Story {
        let story = Story(
            user: user,
            profileImage: "person.fill",
            isLive: false,
            hasNewStory: true,
            viewedAt: nil,
            imageURL: imageURL,
            text: text
        )
        
        myStories.append(story)
        stories.insert(story, at: 0)
        saveStories()
        
        return story
    }
    
    func viewStory(_ storyId: UUID) {
        if let index = stories.firstIndex(where: { $0.id == storyId }) {
            stories[index].hasNewStory = false
            stories[index].viewedAt = Date()
            saveStories()
        }
    }
    
    func deleteStory(_ storyId: UUID) {
        stories.removeAll { $0.id == storyId }
        myStories.removeAll { $0.id == storyId }
        saveStories()
    }
    
    func getStoryViewers(_ storyId: UUID) -> [String] {
        // In a real app, this would fetch from server
        // For now, return mock data
        return ["User1", "User2", "User3"]
    }
    
    func addStoryReply(to storyId: UUID, message: String, from userId: String) {
        // This would send a message to the story owner
        // For now, just log it
        print("Reply to story \(storyId): \(message) from \(userId)")
    }
    
    // MARK: - Story Expiration
    
    private func startExpirationTimer() {
        Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            self?.removeExpiredStories()
        }
    }
    
    private func removeExpiredStories() {
        let now = Date()
        let expirationInterval = storyExpirationHours * 3600
        
        stories.removeAll { story in
            let storyAge = now.timeIntervalSince(story.viewedAt ?? Date())
            return storyAge > expirationInterval
        }
        
        myStories.removeAll { story in
            let storyAge = now.timeIntervalSince(story.viewedAt ?? Date())
            return storyAge > expirationInterval
        }
        
        saveStories()
    }
    
    func getTimeRemaining(for story: Story) -> String {
        let creationDate = story.viewedAt ?? Date()
        let expirationDate = creationDate.addingTimeInterval(storyExpirationHours * 3600)
        let remaining = expirationDate.timeIntervalSince(Date())
        
        if remaining <= 0 {
            return "Expired"
        }
        
        let hours = Int(remaining / 3600)
        if hours > 0 {
            return "\(hours)h left"
        }
        
        let minutes = Int(remaining / 60)
        return "\(minutes)m left"
    }
    
    // MARK: - Persistence
    
    private func loadStories() {
        if let saved = persistenceService.loadStories() {
            stories = saved
            myStories = saved.filter { $0.user == "You" }
        } else {
            // Load default mock stories
            stories = createMockStories()
            saveStories()
        }
    }
    
    private func saveStories() {
        persistenceService.saveStories(stories)
    }
    
    private func createMockStories() -> [Story] {
        return [
            Story(user: "You", profileImage: "person.fill", isLive: false, hasNewStory: false),
            Story(user: "Alex_Smi", profileImage: "person.circle.fill", isLive: true, hasNewStory: true),
            Story(user: "Jane_D", profileImage: "person.crop.circle", isLive: false, hasNewStory: true),
            Story(user: "PandaLover", profileImage: "pawprint.circle.fill", isLive: false, hasNewStory: false),
            Story(user: "StartupLife", profileImage: "building.2.crop.circle", isLive: true, hasNewStory: true),
            Story(user: "TechGuru", profileImage: "cpu", isLive: false, hasNewStory: false)
        ]
    }
}
