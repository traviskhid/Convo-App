//
//  SearchService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation

/// Service for searching messages and chats
final class SearchService: ObservableObject {
    @Published var searchResults: [SearchResult] = []
    @Published var recentSearches: [String] = []
    
    private let persistenceService = PersistenceService.shared
    private let maxRecentSearches = 10
    
    static let shared = SearchService()
    
    private init() {
        loadRecentSearches()
    }
    
    // MARK: - Search
    
    func searchMessages(query: String, in chats: [Chat]) -> [SearchResult] {
        guard !query.isEmpty else { return [] }
        
        var results: [SearchResult] = []
        let lowercasedQuery = query.lowercased()
        
        for chat in chats {
            // Search in chat messages
            for message in chat.messages {
                if message.text.lowercased().contains(lowercasedQuery) {
                    let result = SearchResult(
                        id: UUID(),
                        type: .message,
                        chatId: chat.id,
                        chatName: getChatName(from: chat),
                        message: message,
                        matchedText: message.text,
                        timestamp: message.timestamp
                    )
                    results.append(result)
                }
            }
            
            // Search in chat names
            let chatName = getChatName(from: chat)
            if chatName.lowercased().contains(lowercasedQuery) {
                let result = SearchResult(
                    id: UUID(),
                    type: .chat,
                    chatId: chat.id,
                    chatName: chatName,
                    message: nil,
                    matchedText: chatName,
                    timestamp: chat.lastMessageTime
                )
                results.append(result)
            }
        }
        
        // Sort by relevance (most recent first)
        results.sort { $0.timestamp > $1.timestamp }
        
        // Save to recent searches
        addToRecentSearches(query)
        
        return results
    }
    
    func searchInChat(query: String, messages: [Message]) -> [Message] {
        guard !query.isEmpty else { return [] }
        
        let lowercasedQuery = query.lowercased()
        return messages.filter { $0.text.lowercased().contains(lowercasedQuery) }
    }
    
    func highlightMatches(in text: String, query: String) -> [(range: Range<String.Index>, isMatch: Bool)] {
        guard !query.isEmpty else { return [(text.startIndex..<text.endIndex, false)] }
        
        var result: [(range: Range<String.Index>, isMatch: Bool)] = []
        let lowercasedText = text.lowercased()
        let lowercasedQuery = query.lowercased()
        
        var currentIndex = text.startIndex
        
        while currentIndex < text.endIndex {
            if let range = lowercasedText.range(of: lowercasedQuery, range: currentIndex..<text.endIndex) {
                // Add non-matching part before the match
                if currentIndex < range.lowerBound {
                    result.append((currentIndex..<range.lowerBound, false))
                }
                
                // Add matching part
                result.append((range, true))
                currentIndex = range.upperBound
            } else {
                // Add remaining non-matching part
                result.append((currentIndex..<text.endIndex, false))
                break
            }
        }
        
        return result
    }
    
    // MARK: - Recent Searches
    
    private func addToRecentSearches(_ query: String) {
        // Remove if already exists
        recentSearches.removeAll { $0 == query }
        
        // Add to beginning
        recentSearches.insert(query, at: 0)
        
        // Limit to max recent searches
        if recentSearches.count > maxRecentSearches {
            recentSearches = Array(recentSearches.prefix(maxRecentSearches))
        }
        
        saveRecentSearches()
    }
    
    func clearRecentSearches() {
        recentSearches.removeAll()
        saveRecentSearches()
    }
    
    func removeRecentSearch(_ query: String) {
        recentSearches.removeAll { $0 == query }
        saveRecentSearches()
    }
    
    // MARK: - Persistence
    
    private func loadRecentSearches() {
        if let saved = persistenceService.loadUserPreference(forKey: "recentSearches", as: [String].self) {
            recentSearches = saved
        }
    }
    
    private func saveRecentSearches() {
        persistenceService.saveUserPreference(recentSearches, forKey: "recentSearches")
    }
    
    // MARK: - Helpers
    
    private func getChatName(from chat: Chat) -> String {
        if chat.participants.count == 1 {
            return chat.participants[0].name
        } else {
            return chat.participants.map { $0.name }.joined(separator: ", ")
        }
    }
}

// MARK: - SearchResult Model

struct SearchResult: Identifiable {
    enum ResultType {
        case message
        case chat
        case contact
    }
    
    let id: UUID
    let type: ResultType
    let chatId: UUID
    let chatName: String
    let message: Message?
    let matchedText: String
    let timestamp: Date
}
