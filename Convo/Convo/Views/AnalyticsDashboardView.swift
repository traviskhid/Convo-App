//
//  AnalyticsDashboardView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI
import Charts

struct AnalyticsDashboardView: View {
    @StateObject private var analyticsService = AnalyticsService.shared
    @State private var selectedTimeRange: TimeRange = .week
    @State private var showDetailedMetrics = false
    
    enum TimeRange: String, CaseIterable {
        case day = "Today"
        case week = "This Week"
        case month = "This Month"
        case all = "All Time"
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Time Range Picker
                    Picker("Time Range", selection: $selectedTimeRange) {
                        ForEach(TimeRange.allCases, id: \.self) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    // Overview Cards
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        MetricCard(
                            title: "Screen Views",
                            value: "\(analyticsService.userMetrics.screenViews)",
                            icon: "eye.fill",
                            color: .blue
                        )
                        
                        MetricCard(
                            title: "Posts Liked",
                            value: "\(analyticsService.userMetrics.postsLiked)",
                            icon: "heart.fill",
                            color: .red
                        )
                        
                        MetricCard(
                            title: "Comments",
                            value: "\(analyticsService.userMetrics.commentsPosted)",
                            icon: "bubble.left.fill",
                            color: .green
                        )
                        
                        MetricCard(
                            title: "Live Streams",
                            value: "\(analyticsService.userMetrics.liveStreamsStarted)",
                            icon: "video.fill",
                            color: .purple
                        )
                    }
                    .padding(.horizontal)
                    
                    // Daily Activity Chart
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Daily Activity")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        let dailyActivity = analyticsService.getDailyActivity()
                        if !dailyActivity.isEmpty {
                            VStack(spacing: 8) {
                                ForEach(Array(dailyActivity.keys.sorted()), id: \.self) { key in
                                    HStack {
                                        Text(key.replacingOccurrences(of: "_", with: " ").capitalized)
                                            .font(.subheadline)
                                        Spacer()
                                        Text("\(dailyActivity[key] ?? 0)")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        } else {
                            Text("No activity data available")
                                .foregroundColor(.secondary)
                                .padding()
                        }
                    }
                    
                    // Top Screens
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Most Visited Screens")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        let topScreens = analyticsService.getTopScreens()
                        if !topScreens.isEmpty {
                            VStack(spacing: 8) {
                                ForEach(Array(topScreens.prefix(5).enumerated()), id: \.offset) { index, screen in
                                    HStack {
                                        Text("\(index + 1).")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.blue)
                                        Text(screen.0.replacingOccurrences(of: "_", with: " ").capitalized)
                                            .font(.subheadline)
                                        Spacer()
                                        Text("\(screen.1)")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // Search Trends
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Search Trends")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        let searchTrends = analyticsService.getSearchTrends()
                        if !searchTrends.isEmpty {
                            VStack(spacing: 8) {
                                ForEach(Array(searchTrends.prefix(5).enumerated()), id: \.offset) { index, trend in
                                    HStack {
                                        Text("\(index + 1).")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.green)
                                        Text(trend.0)
                                            .font(.subheadline)
                                        Spacer()
                                        Text("\(trend.1)")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // Detailed Metrics Button
                    Button(action: {
                        showDetailedMetrics = true
                    }) {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                            Text("View Detailed Metrics")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Clear Data Button
                    Button(action: {
                        analyticsService.clearAllData()
                    }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Clear All Data")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showDetailedMetrics) {
            DetailedMetricsView()
                .environmentObject(analyticsService)
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct DetailedMetricsView: View {
    @EnvironmentObject var analyticsService: AnalyticsService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("User Activity") {
                    MetricRow(title: "Screen Views", value: "\(analyticsService.userMetrics.screenViews)")
                    MetricRow(title: "User Actions", value: "\(analyticsService.userMetrics.userActions)")
                    MetricRow(title: "Time Spent", value: formatTime(analyticsService.userMetrics.timeSpentInApp))
                }
                
                Section("Content Interaction") {
                    MetricRow(title: "Posts Liked", value: "\(analyticsService.userMetrics.postsLiked)")
                    MetricRow(title: "Comments Posted", value: "\(analyticsService.userMetrics.commentsPosted)")
                    MetricRow(title: "Posts Shared", value: "\(analyticsService.userMetrics.postsShared)")
                }
                
                Section("Live Streaming") {
                    MetricRow(title: "Streams Started", value: "\(analyticsService.userMetrics.liveStreamsStarted)")
                    MetricRow(title: "Streams Ended", value: "\(analyticsService.userMetrics.liveStreamsEnded)")
                }
                
                Section("Search Activity") {
                    MetricRow(title: "Searches Performed", value: "\(analyticsService.userMetrics.searchesPerformed)")
                }
                
                Section("Recent Events") {
                    ForEach(analyticsService.events.suffix(10).reversed()) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.name.replacingOccurrences(of: "_", with: " ").capitalized)
                                .font(.headline)
                            Text(event.timestamp, style: .relative)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Detailed Metrics")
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
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        return "\(hours)h \(minutes)m"
    }
}

struct MetricRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
    }
}

struct AnalyticsDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        AnalyticsDashboardView()
    }
}
