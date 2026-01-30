//
//  Chat.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

/// Represents a chat conversation
struct Chat: Identifiable, Codable {
    let id: UUID
    let participants: [UserProfile]
    let lastMessage: String
    let lastMessageTime: Date
    var unreadCount: Int
    var messages: [Message]
    
    init(
        id: UUID = UUID(),
        participants: [UserProfile],
        lastMessage: String,
        lastMessageTime: Date,
        unreadCount: Int = 0,
        messages: [Message] = []
    ) {
        self.id = id
        self.participants = participants
        self.lastMessage = lastMessage
        self.lastMessageTime = lastMessageTime
        self.unreadCount = unreadCount
        self.messages = messages
    }
    
    // Legacy initializer for compatibility
    init(
        user: String,
        profileImage: String,
        lastMessage: String,
        timestamp: String,
        unreadCount: Int = 0,
        isOnline: Bool = false
    ) {
        self.id = UUID()
        self.participants = [UserProfile(name: user, username: user.lowercased(), email: "\(user.lowercased())@example.com", profileImage: profileImage)]
        self.lastMessage = lastMessage
        self.lastMessageTime = Date()
        self.unreadCount = unreadCount
        self.messages = []
    }
}


