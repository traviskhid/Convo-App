//
//  OfflineIndicator.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI

struct OfflineIndicator: View {
    @EnvironmentObject var offlineManager: OfflineManager
    
    var body: some View {
        if !offlineManager.isOnline {
            HStack {
                Image(systemName: "wifi.slash")
                    .foregroundColor(.white)
                Text("You're offline")
                    .font(.caption)
                    .foregroundColor(.white)
                Spacer()
                if !offlineManager.pendingActions.isEmpty {
                    Text("\(offlineManager.pendingActions.count) pending")
                        .font(.caption)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.orange)
            .cornerRadius(8)
            .padding(.horizontal)
        }
    }
}
