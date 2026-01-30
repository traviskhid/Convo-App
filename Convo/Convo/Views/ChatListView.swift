//
//  ChatListView.swift
//  Convo
//
//  Created by Traviskhid on 05/10/2025.
//

import SwiftUI

/// Direct Messaging List (WhatsApp style) with real-time updates
struct ChatListView: View {
    @EnvironmentObject var dataService: DataService
    @StateObject private var realtimeService = RealtimeMessagingService.shared
    @StateObject private var searchService = SearchService.shared
    
    @State private var searchText = ""
    @State private var showNewChatSheet = false
    
    var filteredChats: [Chat] {
        if searchText.isEmpty {
            return dataService.chats.sorted { $0.lastMessageTime > $1.lastMessageTime }
        } else {
            return dataService.chats.filter { chat in
                let name = chat.participants.first?.name ?? "Unknown"
                return name.localizedCaseInsensitiveContains(searchText) ||
                       chat.lastMessage.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(filteredChats) { chat in
                    NavigationLink {
                        ChatDetailView(chatUser: chat.participants.first?.name ?? "Unknown")
                    } label: {
                        ChatRow(chat: chat)
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))
            .navigationTitle("Chats")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        // Profile action
                    } label: {
                        Image(systemName: "person.circle")
                            .foregroundColor(AppConstants.Colors.primary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { 
                        showNewChatSheet = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .foregroundColor(AppConstants.Colors.primary)
                    }
                    .hapticFeedback()
                }
            }
            .sheet(isPresented: $showNewChatSheet) {
                NewChatView()
            }
        }
    }
}

struct NewChatView: View {
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var showCreateGroup = false
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Button(action: {
                        showCreateGroup = true
                    }) {
                        Label("New Group", systemImage: "person.2.fill")
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        // New contact action
                        dismiss()
                    }) {
                        Label("New Contact", systemImage: "person.fill.badge.plus")
                            .foregroundColor(.blue)
                    }
                }
                
                Section("Suggested") {
                    ForEach(0..<5) { i in
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.title2)
                                .foregroundColor(.gray)
                            Text("User \(i + 1)")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("New Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showCreateGroup) {
                CreateGroupView()
            }
        }
    }
}

// ChatRow extracted to Views/Components/ChatRow.swift
