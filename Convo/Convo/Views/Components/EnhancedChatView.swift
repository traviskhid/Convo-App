//
//  EnhancedChatView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct EnhancedChatView: View {
    @StateObject private var chatManager = ChatManager()
    @State private var messageText = ""
    @State private var showReactions = false
    @State private var selectedMessage: Message?
    @State private var showReply = false
    @State private var replyToMessage: Message?
    
    let chat: Chat
    
    var body: some View {
        VStack(spacing: 0) {
            // Messages List
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chat.messages) { message in
                            EnhancedMessageBubble(
                                message: message,
                                onReaction: { reaction in
                                    chatManager.addReaction(reaction, to: message)
                                },
                                onReply: { message in
                                    replyToMessage = message
                                    showReply = true
                                },
                                onLongPress: { message in
                                    selectedMessage = message
                                    showReactions = true
                                }
                            )
                            .id(message.id)
                        }
                    }
                    .padding()
                }
                .onAppear {
                    if let lastMessage = chat.messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            // Reply Preview
            if let replyMessage = replyToMessage {
                ReplyPreviewView(
                    message: replyMessage,
                    onCancel: {
                        replyToMessage = nil
                    }
                )
            }
            
            // Message Input
            MessageInputView(
                text: $messageText,
                replyTo: replyToMessage,
                onSend: sendMessage,
                onCancelReply: {
                    replyToMessage = nil
                }
            )
        }
        .navigationTitle(chat.participants.first?.name ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showReactions) {
            if let message = selectedMessage {
                ReactionPickerView(
                    message: message,
                    onReaction: { reaction in
                        chatManager.addReaction(reaction, to: message)
                        showReactions = false
                    }
                )
            }
        }
        .onAppear {
            chatManager.loadMessages(for: chat.id)
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let newMessage = Message(
            text: messageText,
            sender: .user,
            senderId: "current_user",
            timestamp: Date(),
            isRead: false,
            reactions: [:]
        )
        
        chatManager.sendMessage(newMessage)
        messageText = ""
        replyToMessage = nil
    }
}

struct EnhancedMessageBubble: View {
    let message: Message
    let onReaction: (String) -> Void
    let onReply: (Message) -> Void
    let onLongPress: (Message) -> Void
    
    @State private var showReactionMenu = false
    @State private var isPressed = false
    
    private var isFromCurrentUser: Bool {
        message.senderId == "current_user"
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if !isFromCurrentUser {
                // Avatar
                AsyncImage(url: URL(string: "https://via.placeholder.com/40")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(width: 32, height: 32)
                .clipShape(Circle())
            }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                // Message Content
                VStack(alignment: .leading, spacing: 4) {
                    // Message Text
                    Text(message.text)
                        .font(.body)
                        .foregroundColor(isFromCurrentUser ? .white : .primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(isFromCurrentUser ? Color.blue : Color(.systemGray5))
                        )
                        .scaleEffect(isPressed ? 0.95 : 1.0)
                        .animation(.easeInOut(duration: 0.1), value: isPressed)
                }
                
                // Reactions
                if !message.reactions.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(Array(message.reactions.keys), id: \.self) { reaction in
                            Button(action: {
                                onReaction(reaction)
                            }) {
                                Text(reaction)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                            }
                        }
                    }
                }
                
                // Timestamp and Status
                HStack(spacing: 4) {
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    if isFromCurrentUser {
                        Image(systemName: message.isRead ? "checkmark.circle.fill" : "checkmark.circle")
                            .font(.caption2)
                            .foregroundColor(message.isRead ? .blue : .gray)
                    }
                }
            }
            
            if isFromCurrentUser {
                Spacer()
            }
        }
        .onLongPressGesture {
            onLongPress(message)
        } onPressingChanged: { pressing in
            isPressed = pressing
        }
        .contextMenu {
            Button(action: {
                onReply(message)
            }) {
                Label("Reply", systemImage: "arrowshape.turn.up.left")
            }
            
            Button(action: {
                onReaction("❤️")
            }) {
                Label("Love", systemImage: "heart")
            }
            
            Button(action: {
                onReaction("😂")
            }) {
                Label("Laugh", systemImage: "face.smiling")
            }
        }
    }
}

struct ReplyContextView: View {
    let replyToId: UUID
    
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Color.blue.opacity(0.3))
                .frame(width: 3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Replying to message")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Original message content...")
                    .font(.caption)
                    .foregroundColor(.primary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct ReplyPreviewView: View {
    let message: Message
    let onCancel: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Replying to message")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Previous message")
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Button(action: onCancel) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

struct MessageInputView: View {
    @Binding var text: String
    let replyTo: Message?
    let onSend: () -> Void
    let onCancelReply: () -> Void
    
    @State private var showEmojiPicker = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Reply Preview
            if let replyMessage = replyTo {
                ReplyPreviewView(
                    message: replyMessage,
                    onCancel: onCancelReply
                )
            }
            
            // Input Bar
            HStack(spacing: 12) {
                // Emoji Button
                Button(action: {
                    showEmojiPicker.toggle()
                }) {
                    Image(systemName: "face.smiling")
                        .foregroundColor(.blue)
                        .font(.title2)
                }
                
                // Text Input
                HStack {
                    TextField("Message", text: $text, axis: .vertical)
                        .lineLimit(1...4)
                        .textFieldStyle(PlainTextFieldStyle())
                    
                    if !text.isEmpty {
                        Button(action: onSend) {
                            Image(systemName: "arrow.up.circle.fill")
                                .foregroundColor(.blue)
                                .font(.title2)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .cornerRadius(20)
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showEmojiPicker) {
            EmojiPickerView { emoji in
                text += emoji
                showEmojiPicker = false
            }
        }
    }
}

struct EmojiPickerView: View {
    let onEmojiSelected: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    
    private let emojiCategories = [
        "😀😃😄😁😆😅😂🤣😊😇",
        "🙂🙃😉😌😍🥰😘😗😙😚",
        "😋😛😝😜🤪🤨🧐🤓😎🤩",
        "🥳😏😒😞😔😟😕🙁☹️😣",
        "😖😫😩🥺😢😭😤😠😡🤬",
        "❤️🧡💛💚💙💜🖤🤍🤎💔"
    ]
    
    var body: some View {
        NavigationView {
            VStack {
                ForEach(emojiCategories, id: \.self) { category in
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 10), spacing: 8) {
                        ForEach(Array(category), id: \.self) { emoji in
                            Button(action: {
                                onEmojiSelected(String(emoji))
                            }) {
                                Text(String(emoji))
                                    .font(.title2)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Emoji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ReactionPickerView: View {
    let message: Message
    let onReaction: (String) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    private let reactions = ["❤️", "😂", "😮", "😢", "😡", "👍", "👎"]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Add Reaction")
                .font(.headline)
            
            HStack(spacing: 20) {
                ForEach(reactions, id: \.self) { reaction in
                    Button(action: {
                        onReaction(reaction)
                    }) {
                        Text(reaction)
                            .font(.title)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(20)
                    }
                }
            }
            
            Button("Cancel") {
                dismiss()
            }
            .foregroundColor(.blue)
        }
        .padding()
    }
}

// MARK: - Chat Manager

class ChatManager: ObservableObject {
    @Published var messages: [Message] = []
    
    func loadMessages(for chatId: UUID) {
        // Load messages from storage/network
        // This would typically load from Core Data or a backend
    }
    
    func sendMessage(_ message: Message) {
        messages.append(message)
        // Persist to storage/network
    }
    
    func addReaction(_ reaction: String, to message: Message) {
        // Update message reactions
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            var updatedMessage = messages[index]
            if updatedMessage.reactions[reaction] != nil {
                updatedMessage.reactions[reaction]! += 1
            } else {
                updatedMessage.reactions[reaction] = 1
            }
            messages[index] = updatedMessage
        }
    }
}

struct EnhancedChatView_Previews: PreviewProvider {
    static var previews: some View {
        EnhancedChatView(chat: Chat(
            id: UUID(),
            participants: [UserProfile(name: "John Doe", username: "johndoe", email: "john@example.com")],
            lastMessage: "Hello!",
            lastMessageTime: Date(),
            unreadCount: 2,
            messages: []
        ))
    }
}
