//
//  LocalPost.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation
import SwiftUI

/// Represents a local, optionally anonymous post (Jodel style).
struct LocalPost: Identifiable, Codable {
    let id: UUID
    let content: String
    let distance: String
    let isAnonymous: Bool
    var upvotes: Int
    private let colorString: String
    let createdAt: Date
    
    var color: Color {
        Color(colorString)
    }
    
    init(content: String, distance: String, isAnonymous: Bool, upvotes: Int, color: Color) {
        self.id = UUID()
        self.content = content
        self.distance = distance
        self.isAnonymous = isAnonymous
        self.upvotes = upvotes
        self.colorString = "\(color)"
        self.createdAt = Date()
    }
    
    enum CodingKeys: String, CodingKey {
        case id, content, distance, isAnonymous, upvotes, colorString, createdAt
    }
}


