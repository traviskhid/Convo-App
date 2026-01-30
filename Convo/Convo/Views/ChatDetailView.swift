//
//  ChatDetailView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI
import PhotosUI

/// Enhanced Chat Detail View with real-time features
struct ChatDetailView: View {
    let chatUser: String
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var notificationManager: NotificationManager
    
    var body: some View {
        ChatDetailInner(
            chatUser: chatUser,
            dataService: dataService,
            notificationManager: notificationManager
        )
    }
}

private struct ChatDetailInner: View {
    let chatUser: String
    @StateObject private var viewModel: ChatViewModel
    @StateObject private var voiceService = VoiceMessageService.shared
    @StateObject private var mediaService = MediaPickerService.shared
    
    @State private var showVoiceRecorder = false
    @State private var showImagePicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var scrollProxy: ScrollViewProxy?
    @State private var isRecordingVoice = false
    
    init(chatUser: String, dataService: DataService, notificationManager: NotificationManager) {
        self.chatUser = chatUser
        _viewModel = StateObject(wrappedValue: ChatViewModel(dataService: dataService, notificationManager: notificationManager))
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Messages ScrollView
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageRow(
                                    message: message,
                                    viewModel: viewModel,
                                    voiceService: voiceService
                                )
                                .id(message.id)
                            }
                            
                            // Typing indicator
                            if viewModel.isTyping {
                                HStack {
                                    TypingIndicatorView(userName: chatUser)
                                        .transition(.opacity.combined(with: .scale))
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                    }
                    .onAppear {
                        scrollProxy = proxy
                        scrollToBottom()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        scrollToBottom()
                    }
                }
                
                // Reply preview
                if let replyTo = viewModel.replyingTo {
                    HStack {
                        ReplyMessageView(
                            replyToText: replyTo.text,
                            replyToSender: replyTo.sender == .user ? "You" : chatUser,
                            onTap: {
                                // Scroll to original message
                                withAnimation {
                                    scrollProxy?.scrollTo(replyTo.id, anchor: .center)
                                }
                            }
                        )
                        
                        Button(action: {
                            viewModel.cancelReply()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                }
                
                // Input Bar
                HStack(spacing: 12) {
                    // Attachment button
                    Menu {
                        Button(action: {
                            showImagePicker = true
                        }) {
                            Label("Photo Library", systemImage: "photo.on.rectangle")
                        }
                        
                        Button(action: {
                            // Camera would go here
                        }) {
                            Label("Camera", systemImage: "camera")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                    
                    // Text field
                    TextField("Message...", text: $viewModel.messageText)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: viewModel.messageText) { newValue in
                            if !newValue.isEmpty && !viewModel.isTyping {
                                viewModel.startTyping()
                            } else if newValue.isEmpty {
                                viewModel.stopTyping()
                            }
                        }
                    
                    // Send/Voice button
                    if viewModel.messageText.isEmpty {
                        // Voice message button
                        Button(action: {
                            startVoiceRecording()
                        }) {
                            Image(systemName: "mic.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    } else {
                        // Send button
                        Button(action: {
                            sendTextMessage()
                        }) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
            }
            
            // Voice recorder overlay
            if showVoiceRecorder {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        voiceService.cancelRecording()
                        showVoiceRecorder = false
                    }
                
                VoiceMessageRecorderView(
                    voiceService: voiceService,
                    isPresented: $showVoiceRecorder,
                    onSend: { path, duration in
                        viewModel.sendVoiceMessage(path: path, duration: duration)
                    }
                )
            }
        }
        .navigationTitle(chatUser)
        .navigationBarTitleDisplayMode(.inline)
        .photosPicker(isPresented: $showImagePicker, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { newItem in
            Task {
                if let newItem = newItem,
                   let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    mediaService.processSelectedImage(image) { path, width, height in
                        if let path = path {
                            viewModel.sendImageMessage(path: path, width: width, height: height)
                        }
                    }
                }
            }
        }
        .onAppear {
            let chatId = chatUser.replacingOccurrences(of: " ", with: "_").lowercased()
            viewModel.loadChat(for: chatUser, chatId: chatId)
        }
    }
    
    private func sendTextMessage() {
        viewModel.sendMessage(viewModel.messageText)
        viewModel.messageText = ""
        viewModel.stopTyping()
    }
    
    private func startVoiceRecording() {
        let success = voiceService.startRecording()
        if success {
            showVoiceRecorder = true
        }
    }
    
    private func scrollToBottom() {
        if let lastMessage = viewModel.messages.last {
            withAnimation {
                scrollProxy?.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

// MARK: - Message Row

private struct MessageRow: View {
    let message: Message
    @ObservedObject var viewModel: ChatViewModel
    @ObservedObject var voiceService: VoiceMessageService
    
    @State private var showContextMenu = false
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.sender == .user {
                Spacer()
            }
            
            VStack(alignment: message.sender == .user ? .trailing : .leading, spacing: 4) {
                // Reply preview if exists
                if let replyToText = message.replyToText,
                   let replyToSender = message.replyToSender {
                    ReplyMessageView(
                        replyToText: replyToText,
                        replyToSender: replyToSender,
                        onTap: {}
                    )
                    .frame(maxWidth: 250)
                }
                
                // Message content
                MessageContentView(message: message, voiceService: voiceService)
                    .contextMenu {
                        Button(action: {
                            viewModel.setReplyTo(message)
                        }) {
                            Label("Reply", systemImage: "arrowshape.turn.up.left")
                        }
                        
                        Button(action: {
                            // Copy text
                            UIPasteboard.general.string = message.text
                        }) {
                            Label("Copy", systemImage: "doc.on.doc")
                        }
                        
                        if message.sender == .user {
                            Button(role: .destructive, action: {
                                viewModel.deleteMessage(message.id)
                            }) {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                
                // Reactions
                if !message.reactions.isEmpty {
                    MessageReactionView(reactions: message.reactions) { emoji in
                        viewModel.addReaction(emoji: emoji, to: message.id)
                    }
                }
                
                // Status and timestamp
                HStack(spacing: 4) {
                    if message.editedAt != nil {
                        Text("edited")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    MessageStatusView(status: message.status, timestamp: message.timestamp)
                }
            }
            
            if message.sender == .other {
                Spacer()
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Message Content View

private struct MessageContentView: View {
    let message: Message
    @ObservedObject var voiceService: VoiceMessageService
    
    var body: some View {
        Group {
            switch message.messageType {
            case .text:
                MessageBubble(text: message.text, isUser: message.sender == .user)
                
            case .voice:
                if let voiceURL = message.voiceMessageURL,
                   let duration = message.voiceDuration {
                    VoiceMessagePlayerView(
                        voiceURL: voiceURL,
                        duration: duration,
                        voiceService: voiceService
                    )
                    .frame(maxWidth: 250)
                }
                
            case .image:
                if let mediaURL = message.mediaURL {
                    MediaMessageView(
                        mediaURL: mediaURL,
                        thumbnailURL: message.thumbnailURL,
                        messageType: .image,
                        width: message.mediaWidth,
                        height: message.mediaHeight
                    )
                }
                
            case .video:
                if let mediaURL = message.mediaURL {
                    MediaMessageView(
                        mediaURL: mediaURL,
                        thumbnailURL: message.thumbnailURL,
                        messageType: .video,
                        width: message.mediaWidth,
                        height: message.mediaHeight
                    )
                }
                
            case .file:
                MessageBubble(text: message.fileName ?? "File", isUser: message.sender == .user)
            }
        }
    }
}

