//
//  Post.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import Foundation
import SwiftUI

/// Represents a main feed post (Facebook/Threads/X style).
struct Post: Identifiable, Hashable, Codable {
    let id: UUID
    let user: String
    let profileImage: String // System icon name for simplicity
    let content: String
    let imageURL: String? // Optional image content
    var likes: Int
    var comments: Int
    let timestamp: String
    let createdAt: Date
    
    init(user: String, profileImage: String, content: String, imageURL: String? = nil, likes: Int = 0, comments: Int = 0, timestamp: String) {
        self.id = UUID()
        self.user = user
        self.profileImage = profileImage
        self.content = content
        self.imageURL = imageURL
        self.likes = likes
        self.comments = comments
        self.timestamp = timestamp
        self.createdAt = Date()
    }
}
 