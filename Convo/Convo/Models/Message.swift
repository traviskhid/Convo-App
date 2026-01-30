//
//  Message.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

/// Represents a message in a chat with enhanced real-time features
struct Message: Identifiable, Codable, Equatable {
    enum Sender: String, Codable { case user, other }
    
    enum MessageType: String, Codable {
        case text
        case voice
        case image
        case video
        case file
    }
    
    enum MessageStatus: String, Codable {
        case sending
        case sent
        case delivered
        case read
        case failed
    }
    
    let id: UUID
    let text: String
    let sender: Sender
    let senderId: String
    let timestamp: Date
    var isRead: Bool
    var reactions: [String: [String]] // emoji: [userIds]
    
    // Enhanced properties
    var messageType: MessageType
    var status: MessageStatus
    var deliveredAt: Date?
    var readAt: Date?
    var editedAt: Date?
    
    // Media properties
    var voiceMessageURL: String?
    var voiceDuration: TimeInterval?
    var mediaURL: String?
    var thumbnailURL: String?
    var mediaWidth: CGFloat?
    var mediaHeight: CGFloat?
    
    // Reply/Thread properties
    var replyToMessageId: UUID?
    var replyToText: String?
    var replyToSender: String?
    
    // File properties
    var fileName: String?
    var fileSize: Int64?
    
    init(
        text: String,
        sender: Sender,
        senderId: String = "user",
        timestamp: Date = Date(),
        isRead: Bool = false,
        reactions: [String: [String]] = [:],
        messageType: MessageType = .text,
        status: MessageStatus = .sending,
        voiceMessageURL: String? = nil,
        voiceDuration: TimeInterval? = nil,
        mediaURL: String? = nil,
        thumbnailURL: String? = nil,
        mediaWidth: CGFloat? = nil,
        mediaHeight: CGFloat? = nil,
        replyToMessageId: UUID? = nil,
        replyToText: String? = nil,
        replyToSender: String? = nil,
        fileName: String? = nil,
        fileSize: Int64? = nil
    ) {
        self.id = UUID()
        self.text = text
        self.sender = sender
        self.senderId = senderId
        self.timestamp = timestamp
        self.isRead = isRead
        self.reactions = reactions
        self.messageType = messageType
        self.status = status
        self.deliveredAt = nil
        self.readAt = nil
        self.editedAt = nil
        self.voiceMessageURL = voiceMessageURL
        self.voiceDuration = voiceDuration
        self.mediaURL = mediaURL
        self.thumbnailURL = thumbnailURL
        self.mediaWidth = mediaWidth
        self.mediaHeight = mediaHeight
        self.replyToMessageId = replyToMessageId
        self.replyToText = replyToText
        self.replyToSender = replyToSender
        self.fileName = fileName
        self.fileSize = fileSize
    }
    
    static func == (lhs: Message, rhs: Message) -> Bool {
        lhs.id == rhs.id
    }
}


