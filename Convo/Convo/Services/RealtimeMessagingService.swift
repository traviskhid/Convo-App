//
//  RealtimeMessagingService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation
import Combine

/// Service for managing real-time messaging features
/// Simulates WebSocket-style real-time messaging with local state management
final class RealtimeMessagingService: ObservableObject {
    @Published var typingUsers: [String: Set<String>] = [:] // chatId: [userIds]
    @Published var onlineUsers: Set<String> = []
    @Published var lastSeenTimestamps: [String: Date] = [:] // userId: lastSeen
    
    private var cancellables = Set<AnyCancellable>()
    private let persistenceService = PersistenceService.shared
    
    static let shared = RealtimeMessagingService()
    
    private init() {
        setupRealtimeSimulation()
    }
    
    // MARK: - Message Delivery Simulation
    
    /// Simulates message delivery and read receipts
    func sendMessage(_ message: Message, in chatId: String, completion: @escaping (Result<Message, Error>) -> Void) {
        var updatedMessage = message
        
        // Simulate network delay for sending
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            updatedMessage.status = .sent
            
            // Simulate delivery after a short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                updatedMessage.status = .delivered
                updatedMessage.deliveredAt = Date()
                
                // Simulate read receipt after another delay (50% chance)
                if Bool.random() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...3)) {
                        updatedMessage.status = .read
                        updatedMessage.readAt = Date()
                        updatedMessage.isRead = true
                        completion(.success(updatedMessage))
                    }
                } else {
                    completion(.success(updatedMessage))
                }
            }
        }
    }
    
    /// Marks a message as read
    func markMessageAsRead(_ messageId: UUID, by userId: String) {
        // This would typically send a read receipt to the server
        NotificationCenter.default.post(
            name: NSNotification.Name("MessageRead"),
            object: nil,
            userInfo: ["messageId": messageId, "userId": userId]
        )
    }
    
    // MARK: - Typing Indicators
    
    /// Broadcasts typing indicator for a user in a chat
    func startTyping(userId: String, in chatId: String) {
        DispatchQueue.main.async {
            if self.typingUsers[chatId] == nil {
                self.typingUsers[chatId] = Set<String>()
            }
            self.typingUsers[chatId]?.insert(userId)
        }
        
        // Auto-stop typing after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.stopTyping(userId: userId, in: chatId)
        }
    }
    
    /// Stops typing indicator for a user in a chat
    func stopTyping(userId: String, in chatId: String) {
        DispatchQueue.main.async {
            self.typingUsers[chatId]?.remove(userId)
            if self.typingUsers[chatId]?.isEmpty == true {
                self.typingUsers.removeValue(forKey: chatId)
            }
        }
    }
    
    /// Checks if anyone is typing in a chat
    func isTyping(in chatId: String) -> Bool {
        return !(typingUsers[chatId]?.isEmpty ?? true)
    }
    
    /// Gets list of users typing in a chat
    func getTypingUsers(in chatId: String) -> [String] {
        return Array(typingUsers[chatId] ?? [])
    }
    
    // MARK: - User Presence
    
    /// Sets a user as online
    func setUserOnline(_ userId: String) {
        DispatchQueue.main.async {
            self.onlineUsers.insert(userId)
            self.lastSeenTimestamps[userId] = Date()
        }
    }
    
    /// Sets a user as offline
    func setUserOffline(_ userId: String) {
        DispatchQueue.main.async {
            self.onlineUsers.remove(userId)
            self.lastSeenTimestamps[userId] = Date()
        }
    }
    
    /// Checks if a user is online
    func isUserOnline(_ userId: String) -> Bool {
        return onlineUsers.contains(userId)
    }
    
    /// Gets last seen timestamp for a user
    func getLastSeen(for userId: String) -> Date? {
        return lastSeenTimestamps[userId]
    }
    
    /// Formats last seen time as a readable string
    func formatLastSeen(for userId: String) -> String {
        guard let lastSeen = lastSeenTimestamps[userId] else {
            return "Last seen recently"
        }
        
        let interval = Date().timeIntervalSince(lastSeen)
        
        if interval < 60 {
            return "Last seen just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "Last seen \(minutes)m ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "Last seen \(hours)h ago"
        } else {
            let days = Int(interval / 86400)
            return "Last seen \(days)d ago"
        }
    }
    
    // MARK: - Real-time Simulation
    
    private func setupRealtimeSimulation() {
        // Simulate random users coming online/offline
        Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.simulatePresenceChanges()
        }
        
        // Simulate random typing indicators
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            self?.simulateTypingIndicators()
        }
    }
    
    private func simulatePresenceChanges() {
        let mockUserIds = ["user1", "user2", "user3", "Sarah (Work)", "Gemini AI"]
        
        // Randomly set users online/offline
        for userId in mockUserIds {
            if Bool.random() {
                if isUserOnline(userId) {
                    setUserOffline(userId)
                } else {
                    setUserOnline(userId)
                }
            }
        }
    }
    
    private func simulateTypingIndicators() {
        let mockChatIds = ["chat1", "chat2", "chat3"]
        let mockUserIds = ["user1", "user2", "user3"]
        
        // Randomly trigger typing indicators
        if Bool.random() {
            let chatId = mockChatIds.randomElement() ?? "chat1"
            let userId = mockUserIds.randomElement() ?? "user1"
            startTyping(userId: userId, in: chatId)
        }
    }
    
    // MARK: - Message Reactions
    
    /// Adds a reaction to a message
    func addReaction(emoji: String, to messageId: UUID, by userId: String, completion: @escaping (Bool) -> Void) {
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            NotificationCenter.default.post(
                name: NSNotification.Name("MessageReactionAdded"),
                object: nil,
                userInfo: ["messageId": messageId, "emoji": emoji, "userId": userId]
            )
            completion(true)
        }
    }
    
    /// Removes a reaction from a message
    func removeReaction(emoji: String, from messageId: UUID, by userId: String, completion: @escaping (Bool) -> Void) {
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            NotificationCenter.default.post(
                name: NSNotification.Name("MessageReactionRemoved"),
                object: nil,
                userInfo: ["messageId": messageId, "emoji": emoji, "userId": userId]
            )
            completion(true)
        }
    }
}
