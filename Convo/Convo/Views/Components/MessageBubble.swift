//
//  MessageBubble.swift
//  Convo
//
//  Extracted by Assistant on 05/10/2025.
//

import SwiftUI

/// Helper for Chat Detail Bubble
struct MessageBubble: View {
    let text: String
    let isUser: Bool
    
    var body: some View {
        Text(text)
            .padding(AppConstants.Spacing.md)
            .background(isUser ? AppConstants.Colors.primary : AppConstants.Colors.surface)
            .foregroundColor(isUser ? .white : AppConstants.Colors.text)
            .cornerRadius(AppConstants.CornerRadius.lg, corners: isUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight])
    }
}



