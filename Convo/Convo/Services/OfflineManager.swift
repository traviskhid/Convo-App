//
//  OfflineManager.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation
import Network
import SwiftUI

final class OfflineManager: ObservableObject {
    static let shared = OfflineManager()
    
    @Published var isOnline: Bool = true
    @Published var isConnected: Bool = true
    @Published var cachedData: [String: Data] = [:]
    @Published var pendingActions: [PendingAction] = []
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private let cacheDirectory: URL
    private let pendingActionsKey = "pending_actions"
    
    private init() {
        // Setup cache directory
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        cacheDirectory = documentsPath.appendingPathComponent("OfflineCache")
        
        // Create cache directory if it doesn't exist
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        
        startNetworkMonitoring()
        loadPendingActions()
    }
    
    // MARK: - Network Monitoring
    
    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isOnline = path.status == .satisfied
                self?.isConnected = path.status == .satisfied
                
                if path.status == .satisfied {
                    self?.processPendingActions()
                }
            }
        }
        monitor.start(queue: queue)
    }
    
    // MARK: - Data Caching
    
    func cacheData<T: Codable>(_ data: T, for key: String) {
        do {
            let encoded = try JSONEncoder().encode(data)
            cachedData[key] = encoded
            
            // Save to disk
            let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
            try encoded.write(to: fileURL)
        } catch {
            print("Failed to cache data for key: \(key), error: \(error)")
        }
    }
    
    func getCachedData<T: Codable>(_ type: T.Type, for key: String) -> T? {
        // Try memory cache first
        if let data = cachedData[key] {
            return try? JSONDecoder().decode(type, from: data)
        }
        
        // Try disk cache
        let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
        if let data = try? Data(contentsOf: fileURL) {
            cachedData[key] = data
            return try? JSONDecoder().decode(type, from: data)
        }
        
        return nil
    }
    
    func removeCachedData(for key: String) {
        cachedData.removeValue(forKey: key)
        
        let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    // MARK: - Offline Actions
    
    func addPendingAction(_ action: PendingAction) {
        pendingActions.append(action)
        savePendingActions()
    }
    
    func removePendingAction(_ action: PendingAction) {
        pendingActions.removeAll { $0.id == action.id }
        savePendingActions()
    }
    
    private func processPendingActions() {
        guard isOnline else { return }
        
        let actionsToProcess = pendingActions
        pendingActions.removeAll()
        
        for action in actionsToProcess {
            processAction(action)
        }
        
        savePendingActions()
    }
    
    private func processAction(_ action: PendingAction) {
        // In a real app, you would make actual network requests here
        // For now, we'll just simulate processing
        print("Processing pending action: \(action.type) - \(action.data)")
        
        // Simulate success/failure
        let success = Bool.random()
        if success {
            print("Action completed successfully")
        } else {
            // Re-add to pending if failed
            pendingActions.append(action)
        }
    }
    
    // MARK: - Data Persistence
    
    private func savePendingActions() {
        if let encoded = try? JSONEncoder().encode(pendingActions) {
            UserDefaults.standard.set(encoded, forKey: pendingActionsKey)
        }
    }
    
    private func loadPendingActions() {
        if let data = UserDefaults.standard.data(forKey: pendingActionsKey),
           let decoded = try? JSONDecoder().decode([PendingAction].self, from: data) {
            pendingActions = decoded
        }
    }
    
    // MARK: - Cache Management
    
    func clearAllCache() {
        cachedData.removeAll()
        pendingActions.removeAll()
        
        // Remove all cache files
        try? FileManager.default.removeItem(at: cacheDirectory)
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        
        savePendingActions()
    }
    
    func getCacheSize() -> Int64 {
        var totalSize: Int64 = 0
        
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey])
            for url in contents {
                let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                if let fileSize = attributes[.size] as? Int64 {
                    totalSize += fileSize
                }
            }
        } catch {
            print("Error calculating cache size: \(error)")
        }
        
        return totalSize
    }
    
    func formatCacheSize() -> String {
        let size = getCacheSize()
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }
}

// MARK: - Data Models

struct PendingAction: Codable, Identifiable {
    let id = UUID()
    let type: ActionType
    let data: [String: String]
    let timestamp: Date
    
    init(type: ActionType, data: [String: String]) {
        self.type = type
        self.data = data
        self.timestamp = Date()
    }
}

enum ActionType: String, Codable, CaseIterable {
    case createPost = "create_post"
    case likePost = "like_post"
    case commentPost = "comment_post"
    case sharePost = "share_post"
    case followUser = "follow_user"
    case sendMessage = "send_message"
    case updateProfile = "update_profile"
    case startLiveStream = "start_live_stream"
    case endLiveStream = "end_live_stream"
}

// MARK: - Offline Support Extensions

extension DataService {
    func enableOfflineSupport() {
        // Cache main feed
        if let feedData = try? JSONEncoder().encode(mainFeed) {
            OfflineManager.shared.cacheData(mainFeed, for: "main_feed")
        }
        
        // Cache stories
        if let storiesData = try? JSONEncoder().encode(stories) {
            OfflineManager.shared.cacheData(stories, for: "stories")
        }
        
        // Cache local sphere
        if let localSphereData = try? JSONEncoder().encode(localSphere) {
            OfflineManager.shared.cacheData(localSphere, for: "local_sphere")
        }
        
        // Cache chats
        if let chatsData = try? JSONEncoder().encode(chats) {
            OfflineManager.shared.cacheData(chats, for: "chats")
        }
    }
    
    func loadOfflineData() {
        // Load cached data when offline
        if let cachedFeed: [Post] = OfflineManager.shared.getCachedData([Post].self, for: "main_feed") {
            mainFeed = cachedFeed
        }
        
        if let cachedStories: [Story] = OfflineManager.shared.getCachedData([Story].self, for: "stories") {
            stories = cachedStories
        }
        
        if let cachedLocalSphere: [LocalPost] = OfflineManager.shared.getCachedData([LocalPost].self, for: "local_sphere") {
            localSphere = cachedLocalSphere
        }
        
        if let cachedChats: [Chat] = OfflineManager.shared.getCachedData([Chat].self, for: "chats") {
            chats = cachedChats
        }
    }
}

// MARK: - Offline Indicator View


