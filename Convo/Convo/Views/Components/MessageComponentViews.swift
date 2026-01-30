//
//  MessageComponentViews.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import SwiftUI

/// View for displaying and adding message reactions
struct MessageReactionView: View {
    let reactions: [String: [String]] // emoji: [userIds]
    let onReact: (String) -> Void
    @State private var showReactionPicker = false
    
    private let commonEmojis = ["❤️", "👍", "😂", "😮", "😢", "🙏"]
    
    var body: some View {
        HStack(spacing: 4) {
            // Display existing reactions
            ForEach(Array(reactions.keys.sorted()), id: \.self) { emoji in
                if let users = reactions[emoji], !users.isEmpty {
                    Button(action: {
                        onReact(emoji)
                    }) {
                        HStack(spacing: 2) {
                            Text(emoji)
                                .font(.caption)
                            Text("\(users.count)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(Color.blue.opacity(0.1))
                        )
                    }
                }
            }
            
            // Add reaction button
            Button(action: {
                showReactionPicker.toggle()
            }) {
                Image(systemName: "plus.circle")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .sheet(isPresented: $showReactionPicker) {
            ReactionPickerView(onSelect: { emoji in
                onReact(emoji)
                showReactionPicker = false
            })
            .presentationDetents([.height(200)])
        }
    }
}

/// Reaction picker sheet
struct ReactionPickerView: View {
    let onSelect: (String) -> Void
    
    private let emojis = [
        ["❤️", "👍", "😂", "😮", "😢", "🙏"],
        ["🔥", "✨", "💯", "👏", "🎉", "💪"],
        ["😍", "🥰", "😊", "😎", "🤔", "😴"]
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("React")
                .font(.headline)
                .padding(.top)
            
            VStack(spacing: 15) {
                ForEach(emojis, id: \.self) { row in
                    HStack(spacing: 20) {
                        ForEach(row, id: \.self) { emoji in
                            Button(action: {
                                onSelect(emoji)
                            }) {
                                Text(emoji)
                                    .font(.system(size: 32))
                            }
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
}

/// View for displaying message delivery/read status
struct MessageStatusView: View {
    let status: Message.MessageStatus
    let timestamp: Date
    
    var body: some View {
        HStack(spacing: 4) {
            Text(formatTime(timestamp))
                .font(.caption2)
                .foregroundColor(.secondary)
            
            statusIcon
        }
    }
    
    @ViewBuilder
    private var statusIcon: some View {
        switch status {
        case .sending:
            Image(systemName: "clock")
                .font(.caption2)
                .foregroundColor(.secondary)
        case .sent:
            Image(systemName: "checkmark")
                .font(.caption2)
                .foregroundColor(.secondary)
        case .delivered:
            HStack(spacing: -2) {
                Image(systemName: "checkmark")
                Image(systemName: "checkmark")
            }
            .font(.caption2)
            .foregroundColor(.secondary)
        case .read:
            HStack(spacing: -2) {
                Image(systemName: "checkmark")
                Image(systemName: "checkmark")
            }
            .font(.caption2)
            .foregroundColor(.blue)
        case .failed:
            Image(systemName: "exclamationmark.circle")
                .font(.caption2)
                .foregroundColor(.red)
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

/// View for displaying replied-to message
struct ReplyMessageView: View {
    let replyToText: String
    let replyToSender: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(Color.blue)
                    .frame(width: 3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(replyToSender)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    Text(replyToText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray6))
            )
        }
    }
}

/// Typing indicator view
struct TypingIndicatorView: View {
    let userName: String?
    @State private var animationPhase = 0
    
    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.gray)
                        .frame(width: 8, height: 8)
                        .scaleEffect(animationPhase == index ? 1.2 : 0.8)
                        .animation(
                            .easeInOut(duration: 0.6)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                            value: animationPhase
                        )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color(.systemGray5))
            )
            
            if let name = userName {
                Text("\(name) is typing...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .onAppear {
            withAnimation {
                animationPhase = 1
            }
        }
    }
}

/// Media message view (images/videos)
struct MediaMessageView: View {
    let mediaURL: String
    let thumbnailURL: String?
    let messageType: Message.MessageType
    let width: CGFloat?
    let height: CGFloat?
    
    @State private var showFullScreen = false
    @State private var image: UIImage?
    
    var body: some View {
        ZStack {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: displayWidth, height: displayHeight)
                    .clipped()
                    .cornerRadius(12)
                    .onTapGesture {
                        showFullScreen = true
                    }
                
                if messageType == .video {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                        .shadow(radius: 10)
                }
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray5))
                    .frame(width: displayWidth, height: displayHeight)
                    .overlay(
                        ProgressView()
                    )
            }
        }
        .onAppear {
            loadImage()
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            FullScreenMediaView(image: image, onDismiss: {
                showFullScreen = false
            })
        }
    }
    
    private var displayWidth: CGFloat {
        min(width ?? 200, 250)
    }
    
    private var displayHeight: CGFloat {
        if let w = width, let h = height, w > 0 {
            let ratio = h / w
            return displayWidth * ratio
        }
        return 200
    }
    
    private func loadImage() {
        let path = thumbnailURL ?? mediaURL
        if let data = PersistenceService.shared.loadMedia(from: path),
           let loadedImage = UIImage(data: data) {
            image = loadedImage
        }
    }
}

/// Full screen media viewer
struct FullScreenMediaView: View {
    let image: UIImage?
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
            
            VStack {
                HStack {
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .padding()
                    }
                }
                Spacer()
            }
        }
    }
}
