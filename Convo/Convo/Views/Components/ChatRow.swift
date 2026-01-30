//
//  ChatRow.swift
//  Convo
//
//  Extracted by Assistant on 05/10/2025.
//

import SwiftUI

/// Component for a single chat list item (WhatsApp style) with real-time indicators
struct ChatRow: View {
    let chat: Chat
    @StateObject private var realtimeService = RealtimeMessagingService.shared
    
    var isTyping: Bool {
        realtimeService.isTyping(in: chat.id.uuidString)
    }
    
    var isOnline: Bool {
        if let participant = chat.participants.first {
            return realtimeService.isUserOnline(participant.id.uuidString)
        }
        return false
    }
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            ZStack(alignment: .bottomTrailing) {
                if let firstParticipant = chat.participants.first {
                    if let profileImage = firstParticipant.profileImage {
                        Image(systemName: profileImage)
                            .resizable()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                            .foregroundColor(AppConstants.Colors.primary)
                    } else {
                        Circle()
                            .fill(AppConstants.Colors.primary.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Text(firstParticipant.name.prefix(1))
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            )
                    }
                    
                    // Online indicator
                    if isOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(getChatName())
                        .font(AppConstants.Typography.headline)
                    Spacer()
                    Text(chat.lastMessageTime, style: .time)
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(chat.unreadCount > 0 ? AppConstants.Colors.primary : AppConstants.Colors.secondaryText)
                }
                
                HStack {
                    if isTyping {
                        Text("Typing...")
                            .font(AppConstants.Typography.subheadline)
                            .foregroundColor(AppConstants.Colors.primary)
                            .italic()
                    } else {
                        Text(chat.lastMessage)
                            .font(AppConstants.Typography.subheadline)
                            .foregroundColor(chat.unreadCount > 0 ? .primary : AppConstants.Colors.secondaryText)
                            .fontWeight(chat.unreadCount > 0 ? .semibold : .regular)
                            .lineLimit(1)
                    }
                    Spacer()
                    
                    if chat.unreadCount > 0 {
                        Text("\(chat.unreadCount)")
                            .font(AppConstants.Typography.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(minWidth: 20, minHeight: 20)
                            .padding(.horizontal, 4)
                            .background(AppConstants.Colors.primary)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(.vertical, AppConstants.Spacing.sm)
    }
    
    private func getChatName() -> String {
        if chat.participants.count == 1 {
            return chat.participants[0].name
        } else {
            return chat.participants.map { $0.name }.joined(separator: ", ")
        }
    }
}


