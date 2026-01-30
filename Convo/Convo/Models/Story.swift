//
//  Story.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

/// Represents an ephemeral Story (Instagram/Snapchat style).
struct Story: Identifiable, Codable {
    let id: UUID
    let user: String
    let profileImage: String
    let isLive: Bool
    var hasNewStory: Bool
    let viewedAt: Date?
    let imageURL: String
    let text: String?
    
    init(
        user: String,
        profileImage: String = "person.fill",
        isLive: Bool = false,
        hasNewStory: Bool = true,
        viewedAt: Date? = nil,
        imageURL: String = "",
        text: String? = nil
    ) {
        self.id = UUID()
        self.user = user
        self.profileImage = profileImage
        self.isLive = isLive
        self.hasNewStory = hasNewStory
        self.viewedAt = viewedAt
        self.imageURL = imageURL
        self.text = text
    }
}
