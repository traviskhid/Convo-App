//
//  EnhancedLiveView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI
import AVFoundation
import Photos

struct EnhancedLiveView: View {
    @State private var hasCamera = false
    @State private var hasMic = false
    @State private var requested = false
    @Environment(\.dismiss) private var dismiss
    
    // Lobby and live state
    @State private var isLive = false
    @State private var countdown: Int? = nil
    @State private var viewerCount: Int = 0
    @State private var chatMessages: [String] = []
    @State private var showControls = true
    @State private var isMuted = false
    @State private var isTorchOn = false
    @State private var isFrontCamera = true
    @State private var showChat = true
    @State private var streamTitle = ""
    @State private var streamDescription = ""
    @State private var showStreamSetup = false
    @State private var showFilters = false
    @State private var selectedFilter = "None"
    
    private let cameraController = CameraController()
    @EnvironmentObject var dataService: DataService
    @State private var liveSessionId: UUID?
    @State private var inputText: String = ""
    
    private let filters = ["None", "Vintage", "B&W", "Sepia", "Cool", "Warm"]
    
    var body: some View {
        ZStack {
            // Camera preview background
            if hasCamera {
                CameraPreviewView(controller: cameraController)
                    .ignoresSafeArea()
            } else {
                LinearGradient(colors: [.black, .gray], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            }
            
            if !isLive {
                // Enhanced Lobby
                VStack(spacing: AppConstants.Spacing.lg) {
                    Text("Go Live")
                        .font(AppConstants.Typography.title)
                        .foregroundColor(.white)
                    
                    // Stream Setup Section
                    if showStreamSetup {
                        VStack(spacing: AppConstants.Spacing.md) {
                            TextField("Stream Title", text: $streamTitle)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.horizontal)
                            
                            TextField("Description (optional)", text: $streamDescription, axis: .vertical)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .lineLimit(3...6)
                                .padding(.horizontal)
                        }
                        .padding()
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(12)
                    }
                    
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
                        HStack {
                            Image(systemName: hasCamera ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(hasCamera ? .green : .red)
                            Text("Camera Access")
                                .foregroundColor(.white)
                        }
                        
                        HStack {
                            Image(systemName: hasMic ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(hasMic ? .green : .red)
                            Text("Microphone Access")
                                .foregroundColor(.white)
                        }
                    }
                    
                    if !hasCamera || !hasMic {
                        Button("Request Permissions") {
                            requestPermissions()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    } else {
                        VStack(spacing: AppConstants.Spacing.md) {
                            if let count = countdown {
                                VStack(spacing: 8) {
                                    Text("Starting in")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text("\(count)")
                                        .font(.system(size: 60, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            } else {
                                VStack(spacing: 12) {
                                    Button(showStreamSetup ? "Start Live Stream" : "Setup Stream") {
                                        if showStreamSetup {
                                            startLiveStream()
                                        } else {
                                            showStreamSetup = true
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.large)
                                    
                                    if !showStreamSetup {
                                        Button("Quick Start") {
                                            startLiveStream()
                                        }
                                        .buttonStyle(.bordered)
                                        .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            } else {
                // Enhanced Live Session UI
                VStack {
                    // Top Status Bar
                    HStack {
                        // Viewer Count with Animation
                        HStack(spacing: 8) {
                            Image(systemName: "eye.fill")
                                .foregroundColor(.white)
                            Text("\(viewerCount)")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(20)
                        
                        Spacer()
                        
                        // Live Indicator
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 8, height: 8)
                                .scaleEffect(1.0)
                                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isLive)
                            
                            Text("LIVE")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.red.opacity(0.8))
                        .cornerRadius(20)
                        
                        Spacer()
                        
                        // Controls Toggle
                        Button(action: { 
                            withAnimation(.spring()) { 
                                showControls.toggle() 
                            } 
                        }) {
                            Image(systemName: showControls ? "chevron.down" : "chevron.up")
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(20)
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Enhanced Chat Overlay
                    if showChat {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(chatMessages.suffix(8), id: \.self) { msg in
                                Text(msg)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.black.opacity(0.4))
                                    .cornerRadius(16)
                                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    }
                    
                    // Enhanced Controls Panel
                    if showControls {
                        VStack(spacing: 16) {
                            // Camera Controls Row
                            HStack(spacing: 20) {
                                // Flip Camera
                                Button(action: flipCamera) {
                                    Image(systemName: "camera.rotate")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(25)
                                }
                                
                                // Torch
                                Button(action: toggleTorch) {
                                    Image(systemName: isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(25)
                                }
                                
                                // Mute/Unmute
                                Button(action: toggleMute) {
                                    Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(25)
                                }
                                
                                // Filters
                                Button(action: { showFilters.toggle() }) {
                                    Image(systemName: "camera.filters")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(25)
                                }
                                
                                // Snapshot
                                Button(action: takeSnapshot) {
                                    Image(systemName: "camera.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(25)
                                }
                            }
                            
                            // Chat Toggle and End Stream
                            HStack(spacing: 20) {
                                Button(action: { showChat.toggle() }) {
                                    HStack {
                                        Image(systemName: showChat ? "bubble.left.fill" : "bubble.left")
                                        Text(showChat ? "Hide Chat" : "Show Chat")
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(20)
                                }
                                
                                Spacer()
                                
                                Button(action: endStream) {
                                    HStack {
                                        Image(systemName: "stop.fill")
                                        Text("End Stream")
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.red.opacity(0.8))
                                    .cornerRadius(20)
                                }
                            }
                            
                            // Comment Input
                            HStack {
                                TextField("Add a comment...", text: $inputText)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .onSubmit {
                                        sendComment()
                                    }
                                
                                Button("Send", action: sendComment)
                                    .buttonStyle(.borderedProminent)
                                    .disabled(inputText.isEmpty)
                            }
                        }
                        .padding()
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(20)
                        .padding(.horizontal)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            requestPermissions()
        }
        .onChange(of: isLive) { newValue in
            if newValue {
                startViewerSimulation()
                startChatSimulation()
            }
        }
        .sheet(isPresented: $showFilters) {
            FilterSelectionView(selectedFilter: $selectedFilter, filters: filters)
        }
    }
    
    // MARK: - Actions
    private func requestPermissions() {
        PermissionsManager.shared.requestCamera { granted in
            hasCamera = granted
        }
        PermissionsManager.shared.requestMicrophone { granted in
            hasMic = granted
        }
    }
    
    private func startLiveStream() {
        showStreamSetup = false
        startCountdown()
    }
    
    private func startCountdown() {
        countdown = 3
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if let current = countdown {
                if current > 1 {
                    countdown = current - 1
                } else {
                    countdown = nil
                    isLive = true
                    timer.invalidate()
                }
            }
        }
    }
    
    private func flipCamera() {
        isFrontCamera.toggle()
        cameraController.flipCamera()
    }
    
    private func toggleTorch() {
        isTorchOn.toggle()
        cameraController.toggleTorch()
    }
    
    private func toggleMute() {
        isMuted.toggle()
        // In a real app, you'd mute/unmute the microphone here
    }
    
    private func takeSnapshot() {
        cameraController.capturePhoto { image in
            if image != nil {
                // Show success feedback
                print("Photo captured!")
            }
        }
    }
    
    private func sendComment() {
        guard !inputText.isEmpty else { return }
        chatMessages.append("You: \(inputText)")
        inputText = ""
    }
    
    private func endStream() {
        isLive = false
        showControls = true
        showChat = true
        viewerCount = 0
        chatMessages.removeAll()
        cameraController.stopSession()
    }
    
    private func startViewerSimulation() {
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { timer in
            if isLive {
                let change = Int.random(in: -2...5)
                viewerCount = max(0, viewerCount + change)
            } else {
                timer.invalidate()
            }
        }
    }
    
    private func startChatSimulation() {
        let sampleComments = [
            "Great stream! 🔥",
            "Love this content!",
            "Amazing quality!",
            "Hello from the chat! 👋",
            "Keep it up!",
            "This is awesome!",
            "First! 🥇",
            "Can you show more of that?"
        ]
        
        Timer.scheduledTimer(withTimeInterval: Double.random(in: 3...8), repeats: true) { timer in
            if isLive {
                if let comment = sampleComments.randomElement() {
                    chatMessages.append(comment)
                }
            } else {
                timer.invalidate()
            }
        }
    }
}

struct FilterSelectionView: View {
    @Binding var selectedFilter: String
    let filters: [String]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Choose a Filter")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    ForEach(filters, id: \.self) { filter in
                        Button(action: {
                            selectedFilter = filter
                            dismiss()
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: "camera.filters")
                                    .font(.system(size: 40))
                                    .foregroundColor(selectedFilter == filter ? .blue : .gray)
                                
                                Text(filter)
                                    .font(.caption)
                                    .foregroundColor(selectedFilter == filter ? .blue : .primary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(selectedFilter == filter ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedFilter == filter ? Color.blue : Color.clear, lineWidth: 2)
                            )
                        }
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Filters")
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
}

struct EnhancedLiveView_Previews: PreviewProvider {
    static var previews: some View {
        EnhancedLiveView()
            .environmentObject(DataService())
    }
}
