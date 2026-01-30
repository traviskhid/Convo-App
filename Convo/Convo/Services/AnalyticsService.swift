//
//  AnalyticsService.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation
import SwiftUI

final class AnalyticsService: ObservableObject {
    static let shared = AnalyticsService()
    
    @Published var events: [AnalyticsEvent] = []
    @Published var userMetrics: UserMetrics = UserMetrics()
    
    private let userDefaults = UserDefaults.standard
    private let eventsKey = "analytics_events"
    private let metricsKey = "user_metrics"
    
    private init() {
        loadStoredData()
    }
    
    // MARK: - Event Tracking
    
    func track(_ event: AnalyticsEvent) {
        DispatchQueue.main.async {
            self.events.append(event)
            self.updateMetrics(for: event)
            self.saveEvents()
        }
    }
    
    func trackScreenView(_ screenName: String, properties: [String: Any] = [:]) {
        let event = AnalyticsEvent(
            name: "screen_view",
            properties: [
                "screen_name": screenName,
                "timestamp": Date().timeIntervalSince1970
            ].merging(properties) { _, new in new }
        )
        track(event)
    }
    
    func trackUserAction(_ action: String, properties: [String: Any] = [:]) {
        let event = AnalyticsEvent(
            name: "user_action",
            properties: [
                "action": action,
                "timestamp": Date().timeIntervalSince1970
            ].merging(properties) { _, new in new }
        )
        track(event)
    }
    
    func trackPostInteraction(_ interaction: PostInteraction, postId: String, properties: [String: Any] = [:]) {
        let event = AnalyticsEvent(
            name: "post_interaction",
            properties: [
                "interaction_type": interaction.rawValue,
                "post_id": postId,
                "timestamp": Date().timeIntervalSince1970
            ].merging(properties) { _, new in new }
        )
        track(event)
    }
    
    func trackLiveStreamEvent(_ event: LiveStreamEvent, properties: [String: Any] = [:]) {
        let analyticsEvent = AnalyticsEvent(
            name: "live_stream_event",
            properties: [
                "event_type": event.rawValue,
                "timestamp": Date().timeIntervalSince1970
            ].merging(properties) { _, new in new }
        )
        track(analyticsEvent)
    }
    
    func trackSearch(_ query: String, resultsCount: Int, category: String = "all") {
        let event = AnalyticsEvent(
            name: "search",
            properties: [
                "query": query,
                "results_count": resultsCount,
                "category": category,
                "timestamp": Date().timeIntervalSince1970
            ]
        )
        track(event)
    }
    
    func trackNotification(_ type: NotificationType, action: String) {
        let typeString: String
        switch type {
        case .info: typeString = "info"
        case .success: typeString = "success"
        case .warning: typeString = "warning"
        case .error: typeString = "error"
        case .like: typeString = "like"
        case .comment: typeString = "comment"
        case .follow: typeString = "follow"
        case .live: typeString = "live"
        case .story: typeString = "story"
        }
        
        let event = AnalyticsEvent(
            name: "notification_interaction",
            properties: [
                "notification_type": typeString,
                "action": action,
                "timestamp": Date().timeIntervalSince1970
            ]
        )
        track(event)
    }
    
    // MARK: - Metrics
    
    private func updateMetrics(for event: AnalyticsEvent) {
        switch event.name {
        case "screen_view":
            userMetrics.screenViews += 1
        case "user_action":
            userMetrics.userActions += 1
        case "post_interaction":
            if let interactionType = event.properties["interaction_type"] as? String {
                switch interactionType {
                case "like":
                    userMetrics.postsLiked += 1
                case "comment":
                    userMetrics.commentsPosted += 1
                case "share":
                    userMetrics.postsShared += 1
                default:
                    break
                }
            }
        case "live_stream_event":
            if let eventType = event.properties["event_type"] as? String {
                switch eventType {
                case "started":
                    userMetrics.liveStreamsStarted += 1
                case "ended":
                    userMetrics.liveStreamsEnded += 1
                default:
                    break
                }
            }
        case "search":
            userMetrics.searchesPerformed += 1
        default:
            break
        }
        
        saveMetrics()
    }
    
    // MARK: - Data Persistence
    
    private func saveEvents() {
        if let encoded = try? JSONEncoder().encode(events) {
            userDefaults.set(encoded, forKey: eventsKey)
        }
    }
    
    private func loadStoredData() {
        // Load events
        if let data = userDefaults.data(forKey: eventsKey),
           let decoded = try? JSONDecoder().decode([AnalyticsEvent].self, from: data) {
            events = decoded
        }
        
        // Load metrics
        if let data = userDefaults.data(forKey: metricsKey),
           let decoded = try? JSONDecoder().decode(UserMetrics.self, from: data) {
            userMetrics = decoded
        }
    }
    
    private func saveMetrics() {
        if let encoded = try? JSONEncoder().encode(userMetrics) {
            userDefaults.set(encoded, forKey: metricsKey)
        }
    }
    
    // MARK: - Analytics Reports
    
    func getDailyActivity() -> [String: Int] {
        let calendar = Calendar.current
        let today = Date()
        let todayEvents = events.filter { event in
            calendar.isDate(Date(timeIntervalSince1970: event.properties["timestamp"] as? TimeInterval ?? 0), inSameDayAs: today)
        }
        
        var activity: [String: Int] = [:]
        for event in todayEvents {
            let name = event.name
            activity[name, default: 0] += 1
        }
        
        return activity
    }
    
    func getTopScreens() -> [(String, Int)] {
        let screenEvents = events.filter { $0.name == "screen_view" }
        var screenCounts: [String: Int] = [:]
        
        for event in screenEvents {
            if let screenName = event.properties["screen_name"] as? String {
                screenCounts[screenName, default: 0] += 1
            }
        }
        
        return screenCounts.sorted { $0.value > $1.value }
    }
    
    func getSearchTrends() -> [(String, Int)] {
        let searchEvents = events.filter { $0.name == "search" }
        var queryCounts: [String: Int] = [:]
        
        for event in searchEvents {
            if let query = event.properties["query"] as? String {
                queryCounts[query, default: 0] += 1
            }
        }
        
        return queryCounts.sorted { $0.value > $1.value }
    }
    
    func clearAllData() {
        events.removeAll()
        userMetrics = UserMetrics()
        userDefaults.removeObject(forKey: eventsKey)
        userDefaults.removeObject(forKey: metricsKey)
    }
}

// MARK: - Data Models

struct AnalyticsEvent: Codable, Identifiable {
    let id = UUID()
    let name: String
    let properties: [String: Any]
    let timestamp: Date
    
    init(name: String, properties: [String: Any]) {
        self.name = name
        self.properties = properties
        self.timestamp = Date()
    }
    
    enum CodingKeys: String, CodingKey {
        case name, properties, timestamp
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        
        // Handle properties decoding
        let propertiesContainer = try container.nestedContainer(keyedBy: DynamicCodingKey.self, forKey: .properties)
        var properties: [String: Any] = [:]
        
        for key in propertiesContainer.allKeys {
            if let stringValue = try? propertiesContainer.decode(String.self, forKey: key) {
                properties[key.stringValue] = stringValue
            } else if let intValue = try? propertiesContainer.decode(Int.self, forKey: key) {
                properties[key.stringValue] = intValue
            } else if let doubleValue = try? propertiesContainer.decode(Double.self, forKey: key) {
                properties[key.stringValue] = doubleValue
            }
        }
        
        self.properties = properties
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(timestamp, forKey: .timestamp)
        
        // Handle properties encoding
        var propertiesContainer = container.nestedContainer(keyedBy: DynamicCodingKey.self, forKey: .properties)
        for (key, value) in properties {
            let codingKey = DynamicCodingKey(stringValue: key)!
            if let stringValue = value as? String {
                try propertiesContainer.encode(stringValue, forKey: codingKey)
            } else if let intValue = value as? Int {
                try propertiesContainer.encode(intValue, forKey: codingKey)
            } else if let doubleValue = value as? Double {
                try propertiesContainer.encode(doubleValue, forKey: codingKey)
            }
        }
    }
}

struct UserMetrics: Codable {
    var screenViews: Int = 0
    var userActions: Int = 0
    var postsLiked: Int = 0
    var commentsPosted: Int = 0
    var postsShared: Int = 0
    var liveStreamsStarted: Int = 0
    var liveStreamsEnded: Int = 0
    var searchesPerformed: Int = 0
    var timeSpentInApp: TimeInterval = 0
    var lastActiveDate: Date = Date()
}

enum PostInteraction: String, CaseIterable {
    case like = "like"
    case comment = "comment"
    case share = "share"
    case save = "save"
    case report = "report"
}

enum LiveStreamEvent: String, CaseIterable {
    case started = "started"
    case ended = "ended"
    case viewerJoined = "viewer_joined"
    case viewerLeft = "viewer_left"
    case commentPosted = "comment_posted"
}

struct DynamicCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    
    init?(stringValue: String) {
        self.stringValue = stringValue
    }
    
    init?(intValue: Int) {
        self.intValue = intValue
        self.stringValue = "\(intValue)"
    }
}
