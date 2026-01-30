//
//  Constants.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// App-wide constants and configuration
struct AppConstants {
    
    // MARK: - Colors
    struct Colors {
        static let primary = Color.teal
        static let secondary = Color.blue
        static let accent = Color.purple
        static let background = Color(.systemBackground)
        static let surface = Color(.secondarySystemBackground)
        static let text = Color.primary
        static let secondaryText = Color.secondary
        
        // Notification colors
        static let success = Color.green
        static let warning = Color.orange
        static let error = Color.red
        static let info = Color.blue
    }
    
    // MARK: - Spacing
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let circular: CGFloat = 50
    }
    
    // MARK: - Animation Durations
    struct AnimationDuration {
        static let fast: Double = 0.2
        static let normal: Double = 0.3
        static let slow: Double = 0.6
        static let verySlow: Double = 1.0
    }
    
    // MARK: - Shadow
    struct Shadow {
        static let light = (color: Color.black.opacity(0.1), radius: CGFloat(5), x: CGFloat(0), y: CGFloat(2))
        static let medium = (color: Color.black.opacity(0.15), radius: CGFloat(10), x: CGFloat(0), y: CGFloat(4))
        static let heavy = (color: Color.black.opacity(0.2), radius: CGFloat(15), x: CGFloat(0), y: CGFloat(6))
    }
    
    // MARK: - Typography
    struct Typography {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title.weight(.semibold)
        static let headline = Font.headline.weight(.semibold)
        static let body = Font.body
        static let subheadline = Font.subheadline
        static let caption = Font.caption
        static let caption2 = Font.caption2
    }
    
    // MARK: - Tab Configuration
    struct Tabs {
        static let feed = (title: "Feed", icon: "house.fill", index: 0)
        static let local = (title: "Local", icon: "pin.fill", index: 1)
        static let create = (title: "Create", icon: "plus.square", index: 2)
        static let chats = (title: "Chats", icon: "message.fill", index: 3)
        static let profile = (title: "Profile", icon: "person.circle.fill", index: 4)
    }
    
    // MARK: - Mock Data
    struct MockData {
        static let userNames = [
            "Alex_Smi", "Sarah_Wilson", "TechGuru", "Foodie_Mike", "Traveler_Jane",
            "PhotoPro_Mike", "CoffeeLover_Sam", "PandaLover", "StartupLife", "Community_News"
        ]
        
        static let profileImages = [
            "person.circle.fill", "person.crop.circle", "person.2.fill", "camera.circle.fill",
            "cpu", "fork.knife.circle", "building.2.crop.circle", "pawprint.circle.fill"
        ]
        
        static let postContent = [
            "Just discovered this amazing app! The animations are so smooth! 🚀",
            "Beautiful day for a walk in the park!",
            "Working on something exciting, can't wait to share! 💻",
            "Coffee break time! ☕️",
            "Weekend vibes are the best vibes! 🌟",
            "The new features are incredible!",
            "Can't believe how much this has improved my daily routine",
            "Sharing some thoughts on the latest updates",
            "Great community here! Thanks everyone for the support 🙏"
        ]
    }
}

