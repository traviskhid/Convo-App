//
//  LiveSession.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import Foundation

struct LiveSession: Identifiable {
    let id = UUID()
    let startedAt: Date
    var endedAt: Date?
    var peakViewers: Int
    var totalMessages: Int
    
    var duration: TimeInterval {
        (endedAt ?? Date()).timeIntervalSince(startedAt)
    }
}


