//
//  GroupChatService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation
import SwiftUI

/// Service for managing group chats
final class GroupChatService: ObservableObject {
    @Published var groupChats: [GroupChat] = []
    
    private let persistenceService = PersistenceService.shared
    
    static let shared = GroupChatService()
    
    private init() {
        loadGroupChats()
    }
    
    // MARK: - Group Chat Management
    
    func createGroupChat(name: String, participants: [UserProfile], createdBy: String) -> GroupChat {
        let groupChat = GroupChat(
            name: name,
            participants: participants,
            admins: [createdBy],
            createdBy: createdBy,
            createdAt: Date()
        )
        
        groupChats.append(groupChat)
        saveGroupChats()
        
        return groupChat
    }
    
    func addParticipant(_ user: UserProfile, to groupId: UUID, by adminId: String) -> Bool {
        guard let index = groupChats.firstIndex(where: { $0.id == groupId }),
              groupChats[index].admins.contains(adminId) else {
            return false
        }
        
        if !groupChats[index].participants.contains(where: { $0.id == user.id }) {
            groupChats[index].participants.append(user)
            saveGroupChats()
            return true
        }
        
        return false
    }
    
    func removeParticipant(userId: UUID, from groupId: UUID, by adminId: String) -> Bool {
        guard let index = groupChats.firstIndex(where: { $0.id == groupId }),
              groupChats[index].admins.contains(adminId) else {
            return false
        }
        
        groupChats[index].participants.removeAll { $0.id == userId }
        groupChats[index].admins.removeAll { $0 == userId.uuidString }
        saveGroupChats()
        
        return true
    }
    
    func makeAdmin(userId: String, in groupId: UUID, by adminId: String) -> Bool {
        guard let index = groupChats.firstIndex(where: { $0.id == groupId }),
              groupChats[index].admins.contains(adminId) else {
            return false
        }
        
        if !groupChats[index].admins.contains(userId) {
            groupChats[index].admins.append(userId)
            saveGroupChats()
            return true
        }
        
        return false
    }
    
    func removeAdmin(userId: String, from groupId: UUID, by adminId: String) -> Bool {
        guard let index = groupChats.firstIndex(where: { $0.id == groupId }),
              groupChats[index].admins.contains(adminId),
              groupChats[index].admins.count > 1 else { // Must have at least one admin
            return false
        }
        
        groupChats[index].admins.removeAll { $0 == userId }
        saveGroupChats()
        
        return true
    }
    
    func updateGroupInfo(groupId: UUID, name: String?, description: String?, icon: String?) -> Bool {
        guard let index = groupChats.firstIndex(where: { $0.id == groupId }) else {
            return false
        }
        
        if let name = name {
            groupChats[index].name = name
        }
        if let description = description {
            groupChats[index].description = description
        }
        if let icon = icon {
            groupChats[index].icon = icon
        }
        
        saveGroupChats()
        return true
    }
    
    func leaveGroup(groupId: UUID, userId: UUID) -> Bool {
        guard let index = groupChats.firstIndex(where: { $0.id == groupId }) else {
            return false
        }
        
        groupChats[index].participants.removeAll { $0.id == userId }
        groupChats[index].admins.removeAll { $0 == userId.uuidString }
        
        // If no participants left, delete the group
        if groupChats[index].participants.isEmpty {
            groupChats.remove(at: index)
        }
        
        saveGroupChats()
        return true
    }
    
    // MARK: - Persistence
    
    private func loadGroupChats() {
        if let saved = persistenceService.loadUserPreference(forKey: "groupChats", as: [GroupChat].self) {
            groupChats = saved
        }
    }
    
    private func saveGroupChats() {
        persistenceService.saveUserPreference(groupChats, forKey: "groupChats")
    }
}

// MARK: - GroupChat Model

struct GroupChat: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String?
    var icon: String?
    var participants: [UserProfile]
    var admins: [String] // User IDs
    let createdBy: String
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String? = nil,
        icon: String? = nil,
        participants: [UserProfile],
        admins: [String],
        createdBy: String,
        createdAt: Date
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.participants = participants
        self.admins = admins
        self.createdBy = createdBy
        self.createdAt = createdAt
    }
}
