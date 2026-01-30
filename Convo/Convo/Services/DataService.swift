//
//  DataService.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import Foundation
import SwiftUI

/// Service for managing app data and mock content
class DataService: ObservableObject {
    @Published var mainFeed: [Post] = []
    @Published var stories: [Story] = []
    @Published var localSphere: [LocalPost] = []
    @Published var chats: [Chat] = []
    @Published var notificationCounts: [String: Int] = [:]
    @Published var liveSessions: [LiveSession] = []
    
    private let persistenceService = PersistenceService.shared
    private let storyService = StoryService.shared
    private let realtimeService = RealtimeMessagingService.shared
    
    init() {
        loadInitialData()
        setupSubscriptions()
        startRealisticUpdates()
    }
    
    private func loadInitialData() {
        // Load posts (mock for now)
        mainFeed = createMockPosts()
        localSphere = createMockLocalPosts()
        
        // Load stories from StoryService
        stories = storyService.stories
        
        // Load chats from Persistence or create mock
        if let savedChats = persistenceService.loadChats() {
            chats = savedChats
        } else {
            chats = createMockChats()
            persistenceService.saveChats(chats)
        }
        
        // Initialize notification counts
        updateNotificationCounts()
    }
    
    private func setupSubscriptions() {
        // Subscribe to StoryService updates
        storyService.$stories
            .assign(to: &$stories)
            
        // In a real app, we would subscribe to RealtimeMessagingService for chat updates
        // For now, we'll just refresh periodically or when actions happen
    }
    
    private func createMockPosts() -> [Post] {
        return [
            Post(user: "Alex_Smi", profileImage: "person.circle.fill", content: "Just posted my new travel vlog! Convo is the perfect place to share moments. #travel #vlog", imageURL: "photo.fill", likes: 345, comments: 22, timestamp: "2h ago"),
            Post(user: "Community_News", profileImage: "newspaper.fill", content: "Emergency meeting announced tonight regarding the new park plan. Details in bio.", imageURL: nil, likes: 110, comments: 7, timestamp: "4h ago"),
            Post(user: "TechGuru", profileImage: "cpu", content: "The new quantum chip architecture is mind-blowing. Full breakdown thread coming soon!", imageURL: "laptopcomputer", likes: 1024, comments: 150, timestamp: "1d ago"),
            Post(user: "Sarah_Wilson", profileImage: "person.crop.circle", content: "Beautiful sunset from my balcony tonight. Sometimes the best moments are the quiet ones. 🌅", imageURL: "photo.fill", likes: 89, comments: 12, timestamp: "3h ago"),
            Post(user: "Foodie_Mike", profileImage: "fork.knife.circle", content: "Just tried the new ramen place downtown. Absolutely incredible! 10/10 would recommend. #foodie #ramen", imageURL: nil, likes: 156, comments: 23, timestamp: "5h ago")
        ]
    }
    
    private func createMockLocalPosts() -> [LocalPost] {
        return [
            LocalPost(content: "Anyone know if the library is open 24/7 during finals week? Need coffee and silence!", distance: "0.5 km", isAnonymous: false, upvotes: 45, color: .blue),
            LocalPost(content: "Just saw a squirrel wearing a tiny hat. Best day ever.", distance: "1.2 km", isAnonymous: true, upvotes: 120, color: .orange),
            LocalPost(content: "Looking for a group to play basketball tonight at the court near the river.", distance: "2.1 km", isAnonymous: false, upvotes: 15, color: .purple),
            LocalPost(content: "Lost my keys at the coffee shop on Main St. If found, please DM me!", distance: "0.8 km", isAnonymous: false, upvotes: 8, color: .green),
            LocalPost(content: "The new pizza place is incredible! Best slice I've had in months.", distance: "1.5 km", isAnonymous: true, upvotes: 67, color: .red)
        ]
    }
    
    private func createMockChats() -> [Chat] {
        return [
            Chat(user: "Sarah (Work)", profileImage: "person.crop.square.fill", lastMessage: "Did you send the final report?", timestamp: "5m ago", unreadCount: 2, isOnline: true),
            Chat(user: "The Family Chat", profileImage: "person.3.fill", lastMessage: "Grandma sent a new recipe!", timestamp: "1h ago", unreadCount: 0, isOnline: false),
            Chat(user: "Gemini AI", profileImage: "brain.head.profile", lastMessage: "Let me know if you need help with your next project.", timestamp: "1d ago", unreadCount: 0, isOnline: true),
            Chat(user: "College Friends", profileImage: "graduationcap.circle.fill", lastMessage: "Reunion planning is going great!", timestamp: "2h ago", unreadCount: 5, isOnline: false),
            Chat(user: "Local Community", profileImage: "house.circle.fill", lastMessage: "Neighborhood cleanup this Saturday", timestamp: "3h ago", unreadCount: 1, isOnline: false)
        ]
    }
    
    // MARK: - Realistic Updates
    private func startRealisticUpdates() {
        // Add new posts periodically
        Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
            self.addRandomPost()
        }
        
        // Update notification counts periodically
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { _ in
            self.updateNotificationCounts()
        }
    }
    
    private func addRandomPost() {
        let users = ["NewUser_\(Int.random(in: 1...100))", "Traveler_Jane", "PhotoPro_Mike", "CoffeeLover_Sam"]
        let profiles = ["person.circle.fill", "person.crop.circle", "person.2.fill", "camera.circle.fill"]
        let contents = [
            "Just discovered this amazing app! The animations are so smooth! 🚀",
            "Beautiful day for a walk in the park!",
            "Working on something exciting, can't wait to share! 💻",
            "Coffee break time! ☕️",
            "Weekend vibes are the best vibes! 🌟"
        ]
        let images = ["photo.fill", "laptopcomputer", "camera.fill", nil]
        
        let newPost = Post(
            user: users.randomElement() ?? "User",
            profileImage: profiles.randomElement() ?? "person.circle.fill",
            content: contents.randomElement() ?? "New post!",
            imageURL: images.randomElement() ?? nil,
            likes: Int.random(in: 1...50),
            comments: Int.random(in: 0...10),
            timestamp: "now"
        )
        
        DispatchQueue.main.async {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                self.mainFeed.insert(newPost, at: 0)
            }
        }
    }
    
    private func updateNotificationCounts() {
        DispatchQueue.main.async {
            withAnimation(.easeInOut(duration: 0.3)) {
                // Calculate unread chats
                let unreadChats = self.chats.reduce(0) { $0 + $1.unreadCount }
                
                self.notificationCounts = [
                    "feed": Int.random(in: 0...3),
                    "local": Int.random(in: 0...1),
                    "chats": unreadChats,
                    "profile": 0
                ]
            }
        }
    }
    
    // MARK: - Public Methods
    func addPost(_ post: Post) {
        DispatchQueue.main.async {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                self.mainFeed.insert(post, at: 0)
            }
        }
    }
    
    func likePost(_ postId: UUID) {
        if let index = mainFeed.firstIndex(where: { $0.id == postId }) {
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.mainFeed[index].likes += 1
                }
            }
        }
    }
    
    func clearNotificationCount(for tab: String) {
        DispatchQueue.main.async {
            withAnimation(.easeOut(duration: 0.3)) {
                self.notificationCounts[tab] = 0
            }
        }
    }
    
    // MARK: - Live Sessions
    func recordLiveStart() -> UUID {
        let session = LiveSession(startedAt: Date(), endedAt: nil, peakViewers: 0, totalMessages: 0)
        liveSessions.append(session)
        return session.id
    }
    
    func recordLiveUpdate(sessionId: UUID, peakViewers: Int? = nil, messagesIncrement: Int = 0) {
        guard let idx = liveSessions.firstIndex(where: { $0.id == sessionId }) else { return }
        if let peak = peakViewers {
            liveSessions[idx].peakViewers = max(liveSessions[idx].peakViewers, peak)
        }
        if messagesIncrement != 0 {
            liveSessions[idx].totalMessages += messagesIncrement
        }
    }
    
    func recordLiveEnd(sessionId: UUID) {
        guard let idx = liveSessions.firstIndex(where: { $0.id == sessionId }) else { return }
        liveSessions[idx].endedAt = Date()
    }
}

