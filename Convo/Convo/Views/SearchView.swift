//
//  SearchView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct SearchView: View {
    @EnvironmentObject var dataService: DataService
    @StateObject private var searchService = SearchService.shared
    
    @State private var searchText = ""
    @State private var selectedTab = 0
    @State private var searchResults: [AnySearchResult] = []
    @State private var isSearching = false
    @State private var trendingHashtags: [String] = []
    
    private let tabs = ["All", "Posts", "Users", "Messages", "Hashtags"]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .onSubmit {
                            performSearch()
                        }
                        .onChange(of: searchText) { newValue in
                            if newValue.isEmpty {
                                searchResults = []
                            }
                        }
                    
                    if !searchText.isEmpty {
                        Button("Clear") {
                            searchText = ""
                            searchResults = []
                            isSearching = false
                        }
                        .foregroundColor(.blue)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Tab Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(0..<tabs.count, id: \.self) { index in
                            Button(action: {
                                selectedTab = index
                                if !searchText.isEmpty {
                                    performSearch()
                                }
                            }) {
                                Text(tabs[index])
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                                    .background(selectedTab == index ? Color.blue : Color(.systemGray6))
                                    .foregroundColor(selectedTab == index ? .white : .primary)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                // Content
                if searchText.isEmpty {
                    // Show recent searches and trending
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            // Recent Searches
                            if !searchService.recentSearches.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Text("Recent Searches")
                                            .font(.headline)
                                        Spacer()
                                        Button("Clear All") {
                                            searchService.clearRecentSearches()
                                        }
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    }
                                    
                                    ForEach(searchService.recentSearches, id: \.self) { search in
                                        HStack {
                                            Image(systemName: "clock")
                                                .foregroundColor(.secondary)
                                            Text(search)
                                                .foregroundColor(.primary)
                                            Spacer()
                                            Button(action: {
                                                searchService.removeRecentSearch(search)
                                            }) {
                                                Image(systemName: "xmark")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                        .padding(.vertical, 4)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            searchText = search
                                            performSearch()
                                        }
                                    }
                                }
                            }
                            
                            // Trending Hashtags
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Trending")
                                    .font(.headline)
                                
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                                    ForEach(trendingHashtags, id: \.self) { hashtag in
                                        Button(action: {
                                            searchText = hashtag
                                            performSearch()
                                        }) {
                                            HStack {
                                                Text(hashtag)
                                                    .font(.subheadline)
                                                    .foregroundColor(.blue)
                                                Spacer()
                                                Image(systemName: "arrow.up.right")
                                                    .font(.caption)
                                                    .foregroundColor(.blue)
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color.blue.opacity(0.1))
                                            .cornerRadius(8)
                                        }
                                    }
                                }
                            }
                            
                            Spacer()
                        }
                        .padding()
                    }
                } else if isSearching {
                    // Loading state
                    VStack {
                        ProgressView()
                            .scaleEffect(1.2)
                        Text("Searching...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchResults.isEmpty {
                    // No results
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        
                        Text("No Results Found")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("Try searching with different keywords")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Search Results
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(searchResults) { result in
                                SearchResultRow(result: result)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            loadTrendingHashtags()
        }
    }
    
    private func performSearch() {
        guard !searchText.isEmpty else { return }
        
        isSearching = true
        
        // Simulate search delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            var results: [AnySearchResult] = []
            
            // Message Search (Real)
            if selectedTab == 0 || selectedTab == 3 { // All or Messages
                let messageResults = searchService.searchMessages(query: searchText, in: dataService.chats)
                results.append(contentsOf: messageResults.map { AnySearchResult(from: $0) })
            }
            
            // Mock Search for other types
            if selectedTab != 3 {
                let mockResults = generateMockResults(for: searchText, type: selectedTab)
                results.append(contentsOf: mockResults)
            }
            
            self.searchResults = results
            self.isSearching = false
        }
    }
    
    private func generateMockResults(for query: String, type: Int) -> [AnySearchResult] {
        let mockResults: [AnySearchResult] = [
            AnySearchResult(
                id: UUID(),
                type: .post,
                title: "Amazing sunset at the beach 🌅",
                subtitle: "Posted by @john_doe",
                imageURL: "photo.fill",
                content: "Just captured this beautiful sunset during my evening walk. The colors were absolutely stunning! #sunset #beach #photography",
                destination: nil
            ),
            AnySearchResult(
                id: UUID(),
                type: .user,
                title: "John Doe",
                subtitle: "@john_doe • 1.2K followers",
                imageURL: "person.circle.fill",
                content: "Photographer & travel enthusiast",
                destination: nil
            ),
            AnySearchResult(
                id: UUID(),
                type: .hashtag,
                title: "#photography",
                subtitle: "2.5K posts",
                imageURL: nil,
                content: "Share your best shots and get inspired by others",
                destination: nil
            )
        ]
        
        return mockResults.filter { result in
            if type == 0 { return true } // All
            if type == 1 { return result.type == .post }
            if type == 2 { return result.type == .user }
            if type == 4 { return result.type == .hashtag } // Adjusted index
            return false
        }
    }
    
    private func loadTrendingHashtags() {
        trendingHashtags = ["#photography", "#travel", "#food", "#fitness", "#art", "#music", "#nature", "#tech"]
    }
}

struct SearchResultRow: View {
    let result: AnySearchResult
    
    var body: some View {
        HStack(spacing: 12) {
            // Image or Icon
            if let imageURL = result.imageURL {
                Image(systemName: imageURL)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                    .foregroundColor(.blue)
            } else {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: result.type == .hashtag ? "number" : "magnifyingglass")
                            .foregroundColor(.blue)
                    )
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(result.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if !result.content.isEmpty {
                    Text(result.content)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // Action Button
            Button(action: {
                // Handle result selection
            }) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// Unified Search Result Model
struct AnySearchResult: Identifiable {
    let id: UUID
    let type: SearchResultType
    let title: String
    let subtitle: String
    let imageURL: String?
    let content: String
    let destination: AnyView? // For navigation
    
    init(id: UUID, type: SearchResultType, title: String, subtitle: String, imageURL: String?, content: String, destination: AnyView?) {
        self.id = id
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.imageURL = imageURL
        self.content = content
        self.destination = destination
    }
    
    init(from serviceResult: SearchResult) {
        self.id = serviceResult.id
        self.type = .message
        self.title = serviceResult.chatName
        self.subtitle = serviceResult.timestamp.formatted(date: .omitted, time: .shortened)
        self.imageURL = "message.fill"
        self.content = serviceResult.matchedText
        self.destination = AnyView(ChatDetailView(chatUser: serviceResult.chatName))
    }
}

enum SearchResultType {
    case post
    case user
    case hashtag
    case message
}

struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        SearchView()
    }
}

