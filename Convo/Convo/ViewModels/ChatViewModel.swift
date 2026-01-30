//
//  ChatViewModel.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for managing chat-related business logic with real-time features
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isTyping = false
    @Published var currentChatUser: String = ""
    @Published var currentChatId: String = ""
    @Published var messageText: String = ""
    @Published var replyingTo: Message?
    
    private let dataService: DataService
    private let notificationManager: NotificationManager
    private let realtimeService = RealtimeMessagingService.shared
    private let persistenceService = PersistenceService.shared
    private let voiceService = VoiceMessageService.shared
    private let mediaService = MediaPickerService.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataService, notificationManager: NotificationManager) {
        self.dataService = dataService
        self.notificationManager = notificationManager
        setupNotificationObservers()
    }
    
    func loadChat(for user: String, chatId: String) {
        currentChatUser = user
        currentChatId = chatId
        
        // Try to load persisted messages first
        if let persistedMessages = persistenceService.loadMessages(for: chatId) {
            messages = persistedMessages
        } else {
            // Load mock messages for this specific chat
            messages = createMockMessages(for: user)
            persistenceService.saveMessages(messages, for: chatId)
        }
        
        // Mark messages as read
        markAllMessagesAsRead()
    }
    
    private func createMockMessages(for user: String) -> [Message] {
        switch user {
        case "Sarah (Work)":
            return [
                Message(text: "Hey! Did you send the final report?", sender: .other, senderId: "sarah", status: .read),
                Message(text: "Yep, reviewing it now. Looks good!", sender: .user, status: .read),
                Message(text: "Cool. Let's chat more later.", sender: .other, senderId: "sarah", status: .read)
            ]
        case "The Family Chat":
            return [
                Message(text: "Grandma sent a new recipe!", sender: .other, senderId: "family", status: .read),
                Message(text: "Can't wait to try it! 😊", sender: .user, status: .read)
            ]
        case "Gemini AI":
            return [
                Message(text: "Let me know if you need help with your next project.", sender: .other, senderId: "gemini", status: .read),
                Message(text: "Thanks! I'll keep that in mind.", sender: .user, status: .read)
            ]
        default:
            return [
                Message(text: "Hello! How are you?", sender: .other, senderId: "other", status: .read),
                Message(text: "I'm doing great, thanks for asking!", sender: .user, status: .read)
            ]
        }
    }
    
    // MARK: - Message Sending
    
    func sendMessage(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        var newMessage = Message(
            text: text,
            sender: .user,
            timestamp: Date(),
            status: .sending,
            replyToMessageId: replyingTo?.id,
            replyToText: replyingTo?.text,
            replyToSender: replyingTo?.sender == .user ? "You" : currentChatUser
        )
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            messages.append(newMessage)
            replyingTo = nil
        }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Send via realtime service
        realtimeService.sendMessage(newMessage, in: currentChatId) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let updatedMessage):
                if let index = self.messages.firstIndex(where: { $0.id == newMessage.id }) {
                    withAnimation {
                        self.messages[index] = updatedMessage
                    }
                }
                self.persistMessages()
                
            case .failure(let error):
                print("Failed to send message: \(error)")
                if let index = self.messages.firstIndex(where: { $0.id == newMessage.id }) {
                    self.messages[index].status = .failed
                }
            }
        }
        
        // Simulate response after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.simulateResponse()
        }
    }
    
    func sendVoiceMessage(path: String, duration: TimeInterval) {
        var newMessage = Message(
            text: "Voice message",
            sender: .user,
            timestamp: Date(),
            messageType: .voice,
            status: .sending,
            voiceMessageURL: path,
            voiceDuration: duration
        )
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            messages.append(newMessage)
        }
        
        // Send via realtime service
        realtimeService.sendMessage(newMessage, in: currentChatId) { [weak self] result in
            guard let self = self else { return }
            
            if case .success(let updatedMessage) = result {
                if let index = self.messages.firstIndex(where: { $0.id == newMessage.id }) {
                    self.messages[index] = updatedMessage
                }
                self.persistMessages()
            }
        }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    func sendImageMessage(path: String, width: CGFloat, height: CGFloat) {
        var newMessage = Message(
            text: "Photo",
            sender: .user,
            timestamp: Date(),
            messageType: .image,
            status: .sending,
            mediaURL: path,
            mediaWidth: width,
            mediaHeight: height
        )
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            messages.append(newMessage)
        }
        
        realtimeService.sendMessage(newMessage, in: currentChatId) { [weak self] result in
            guard let self = self else { return }
            
            if case .success(let updatedMessage) = result {
                if let index = self.messages.firstIndex(where: { $0.id == newMessage.id }) {
                    self.messages[index] = updatedMessage
                }
                self.persistMessages()
            }
        }
    }
    
    private func simulateResponse() {
        let responses = [
            "That sounds great! 👍",
            "I'll check it out later",
            "Thanks for letting me know",
            "Perfect timing!",
            "Got it, thanks! 😊",
            "Interesting! Tell me more",
            "I'll get back to you soon",
            "Sounds like a plan!",
            "Can't wait to hear more",
            "That's awesome! 🎉"
        ]
        
        let response = responses.randomElement() ?? "Ok!"
        var responseMessage = Message(
            text: response,
            sender: .other,
            senderId: currentChatUser.lowercased(),
            timestamp: Date(),
            status: .delivered
        )
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            messages.append(responseMessage)
        }
        
        // Auto-mark as read after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if let index = self.messages.firstIndex(where: { $0.id == responseMessage.id }) {
                self.messages[index].status = .read
                self.messages[index].isRead = true
                self.persistMessages()
            }
        }
        
        // Show notification for new message
        notificationManager.showInAppNotification(
            title: "💬 New Message",
            message: "\(currentChatUser): \(response)",
            type: .info
        )
        
        persistMessages()
    }
    
    // MARK: - Typing Indicators
    
    func startTyping() {
        isTyping = true
        realtimeService.startTyping(userId: "user", in: currentChatId)
        
        // Auto-stop typing after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.isTyping = false
        }
    }
    
    func stopTyping() {
        isTyping = false
        realtimeService.stopTyping(userId: "user", in: currentChatId)
    }
    
    // MARK: - Message Actions
    
    func markMessageAsRead(_ messageId: UUID) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.messages[index].isRead = true
                    self.messages[index].status = .read
                    self.messages[index].readAt = Date()
                }
                self.persistMessages()
            }
        }
    }
    
    func markAllMessagesAsRead() {
        for i in 0..<messages.count {
            if messages[i].sender == .other && !messages[i].isRead {
                messages[i].isRead = true
                messages[i].status = .read
                messages[i].readAt = Date()
            }
        }
        persistMessages()
    }
    
    func addReaction(emoji: String, to messageId: UUID) {
        realtimeService.addReaction(emoji: emoji, to: messageId, by: "user") { [weak self] success in
            guard let self = self, success else { return }
            
            if let index = self.messages.firstIndex(where: { $0.id == messageId }) {
                withAnimation {
                    if self.messages[index].reactions[emoji] != nil {
                        self.messages[index].reactions[emoji]?.append("user")
                    } else {
                        self.messages[index].reactions[emoji] = ["user"]
                    }
                }
                self.persistMessages()
            }
        }
    }
    
    func deleteMessage(_ messageId: UUID) {
        withAnimation {
            messages.removeAll { $0.id == messageId }
        }
        persistMessages()
    }
    
    func setReplyTo(_ message: Message) {
        replyingTo = message
    }
    
    func cancelReply() {
        replyingTo = nil
    }
    
    // MARK: - Persistence
    
    private func persistMessages() {
        persistenceService.saveMessages(messages, for: currentChatId)
    }
    
    // MARK: - Notification Observers
    
    private func setupNotificationObservers() {
        NotificationCenter.default.publisher(for: NSNotification.Name("MessageReactionAdded"))
            .sink { [weak self] notification in
                guard let self = self,
                      let messageId = notification.userInfo?["messageId"] as? UUID,
                      let emoji = notification.userInfo?["emoji"] as? String,
                      let userId = notification.userInfo?["userId"] as? String,
                      let index = self.messages.firstIndex(where: { $0.id == messageId }) else { return }
                
                withAnimation {
                    if self.messages[index].reactions[emoji] != nil {
                        self.messages[index].reactions[emoji]?.append(userId)
                    } else {
                        self.messages[index].reactions[emoji] = [userId]
                    }
                }
            }
            .store(in: &cancellables)
    }
}


