//
//  UserProfile.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

struct UserProfile: Identifiable, Codable {
    let id: UUID
    var name: String
    var username: String
    var email: String
    var profileImage: String?
    
    init(id: UUID = UUID(), name: String, username: String, email: String, profileImage: String? = nil) {
        self.id = id
        self.name = name
        self.username = username
        self.email = email
        self.profileImage = profileImage
    }
}


