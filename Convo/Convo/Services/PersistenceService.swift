//
//  PersistenceService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation

/// Service for persisting app data locally using FileManager and UserDefaults
final class PersistenceService {
    static let shared = PersistenceService()
    
    private let fileManager = FileManager.default
    private let userDefaults = UserDefaults.standard
    
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {
        createDirectoriesIfNeeded()
    }
    
    // MARK: - Directory Setup
    
    private func createDirectoriesIfNeeded() {
        let directories = ["chats", "messages", "media", "voice"]
        
        for dir in directories {
            let dirURL = documentsDirectory.appendingPathComponent(dir)
            if !fileManager.fileExists(atPath: dirURL.path) {
                try? fileManager.createDirectory(at: dirURL, withIntermediateDirectories: true)
            }
        }
    }
    
    // MARK: - Chat Persistence
    
    func saveChats(_ chats: [Chat]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        if let data = try? encoder.encode(chats) {
            let fileURL = documentsDirectory.appendingPathComponent("chats/chats.json")
            try? data.write(to: fileURL)
        }
    }
    
    func loadChats() -> [Chat]? {
        let fileURL = documentsDirectory.appendingPathComponent("chats/chats.json")
        
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try? decoder.decode([Chat].self, from: data)
    }
    
    // MARK: - Message Persistence
    
    func saveMessages(_ messages: [Message], for chatId: String) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        if let data = try? encoder.encode(messages) {
            let fileURL = documentsDirectory.appendingPathComponent("messages/\(chatId).json")
            try? data.write(to: fileURL)
        }
    }
    
    func loadMessages(for chatId: String) -> [Message]? {
        let fileURL = documentsDirectory.appendingPathComponent("messages/\(chatId).json")
        
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try? decoder.decode([Message].self, from: data)
    }
    
    // MARK: - Media Storage
    
    func saveMedia(_ data: Data, filename: String, type: String) -> String? {
        let fileURL = documentsDirectory.appendingPathComponent("\(type)/\(filename)")
        
        do {
            try data.write(to: fileURL)
            return fileURL.path
        } catch {
            print("Error saving media: \(error)")
            return nil
        }
    }
    
    func loadMedia(from path: String) -> Data? {
        let fileURL = URL(fileURLWithPath: path)
        return try? Data(contentsOf: fileURL)
    }
    
    func deleteMedia(at path: String) {
        let fileURL = URL(fileURLWithPath: path)
        try? fileManager.removeItem(at: fileURL)
    }
    
    // MARK: - Voice Message Storage
    
    func saveVoiceMessage(_ data: Data, filename: String) -> String? {
        return saveMedia(data, filename: filename, type: "voice")
    }
    
    func loadVoiceMessage(from path: String) -> Data? {
        return loadMedia(from: path)
    }
    
    // MARK: - Story Persistence
    
    func saveStories(_ stories: [Story]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        if let data = try? encoder.encode(stories) {
            userDefaults.set(data, forKey: "stories")
        }
    }
    
    func loadStories() -> [Story]? {
        guard let data = userDefaults.data(forKey: "stories") else {
            return nil
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try? decoder.decode([Story].self, from: data)
    }
    
    // MARK: - User Preferences
    
    func saveUserPreference<T: Codable>(_ value: T, forKey key: String) {
        if let data = try? JSONEncoder().encode(value) {
            userDefaults.set(data, forKey: key)
        }
    }
    
    func loadUserPreference<T: Codable>(forKey key: String, as type: T.Type) -> T? {
        guard let data = userDefaults.data(forKey: key) else {
            return nil
        }
        return try? JSONDecoder().decode(type, from: data)
    }
    
    // MARK: - Cache Management
    
    func clearAllData() {
        let directories = ["chats", "messages", "media", "voice"]
        
        for dir in directories {
            let dirURL = documentsDirectory.appendingPathComponent(dir)
            try? fileManager.removeItem(at: dirURL)
        }
        
        createDirectoriesIfNeeded()
        
        // Clear UserDefaults
        let domain = Bundle.main.bundleIdentifier!
        userDefaults.removePersistentDomain(forName: domain)
    }
    
    func getCacheSize() -> Int64 {
        var totalSize: Int64 = 0
        let directories = ["chats", "messages", "media", "voice"]
        
        for dir in directories {
            let dirURL = documentsDirectory.appendingPathComponent(dir)
            if let enumerator = fileManager.enumerator(at: dirURL, includingPropertiesForKeys: [.fileSizeKey]) {
                for case let fileURL as URL in enumerator {
                    if let fileSize = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                        totalSize += Int64(fileSize)
                    }
                }
            }
        }
        
        return totalSize
    }
    
    func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
