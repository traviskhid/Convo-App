//
//  LiveView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI
import AVFoundation
import Photos

struct LiveView: View {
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
    private let cameraController = CameraController()
    @EnvironmentObject var dataService: DataService
    @State private var liveSessionId: UUID?
    @State private var inputText: String = ""
    @State private var showStreamSetup = false
    
    var body: some View {
        ZStack {
            // Background mock preview
            // Live camera preview background if camera permitted
            if hasCamera {
                CameraPreviewView(controller: cameraController)
                    .ignoresSafeArea()
            } else {
                LinearGradient(colors: [.black, .gray], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            }
            
            if !isLive {
                // Lobby
                VStack(spacing: AppConstants.Spacing.lg) {
                    Text("Go Live")
                        .font(AppConstants.Typography.title)
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
                        HStack {
                            Image(systemName: hasCamera ? "camera.fill" : "camera")
                                .foregroundColor(hasCamera ? .green : .secondary)
                            Text(hasCamera ? "Camera access granted" : "Camera access required")
                                .foregroundColor(.white)
                        }
                        HStack {
                            Image(systemName: hasMic ? "mic.fill" : "mic")
                                .foregroundColor(hasMic ? .green : .secondary)
                            Text(hasMic ? "Microphone access granted" : "Microphone access required")
                                .foregroundColor(.white)
                        }
                    }
                    
                    HStack(spacing: AppConstants.Spacing.md) {
                        Button("Request Permissions") {
                            requested = true
                            PermissionsManager.shared.requestCamera { granted in hasCamera = granted }
                            PermissionsManager.shared.requestMicrophone { granted in hasMic = granted }
                        }
                        .buttonStyle(.borderedProminent)
                        
                        Button("Start Live") {
                            startCountdown()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!(hasCamera && hasMic))
                    }
                }
                .padding()
            } else {
                // Live session UI
                VStack {
                    HStack {
                        Label("\(viewerCount)", systemImage: "eye.fill")
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.black.opacity(0.4))
                            .cornerRadius(12)
                        Spacer()
                        HStack(spacing: 8) {
                            Button(action: { withAnimation { showControls.toggle() } }) {
                                Image(systemName: "slider.horizontal.3")
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color.black.opacity(0.4))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Mock live chat overlay
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(chatMessages.suffix(6), id: \.self) { msg in
                            Text(msg)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.black.opacity(0.35))
                                .cornerRadius(10)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                        HStack {
                            TextField("Say something...", text: $inputText)
                                .textFieldStyle(.roundedBorder)
                            Button("Send") {
                                let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !trimmed.isEmpty else { return }
                                appendChat("You: \(trimmed)")
                                inputText = ""
                            }
                            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.bottom, AppConstants.Spacing.md)
                    
                    if showControls {
                        controlBar
                    }
                }
            }
            
            // Countdown overlay
            if let count = countdown {
                Text("\(count)")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(.white)
                    .transition(.scale)
            }
        }
    }
}


private extension LiveView {
    var controlBar: some View {
        HStack(spacing: AppConstants.Spacing.lg) {
            Button {
                appendChat("You: 👋")
            } label: {
                Image(systemName: "waveform")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.4))
                    .clipShape(Circle())
            }
            Button {
                cameraController.flipCamera()
                appendChat("System: Switched camera")
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath.camera")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.4))
                    .clipShape(Circle())
            }
            Button {
                cameraController.toggleTorch()
                appendChat("System: Torch toggled")
            } label: {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.yellow)
                    .padding()
                    .background(Color.black.opacity(0.4))
                    .clipShape(Circle())
            }
            Button {
                captureSnapshot()
            } label: {
                Image(systemName: "camera.circle.fill")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.4))
                    .clipShape(Circle())
            }
            Button {
                isMuted.toggle()
            } label: {
                Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.4))
                    .clipShape(Circle())
            }
            Button(role: .destructive) {
                endLive()
            } label: {
                HStack {
                    Image(systemName: "stop.circle.fill")
                    Text("End Live")
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.red.opacity(0.8))
                .cornerRadius(20)
            }
        }
        .padding(.bottom, AppConstants.Spacing.lg)
    }
    func startCountdown() {
        countdown = 3
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if let c = countdown, c > 1 {
                countdown = c - 1
            } else {
                timer.invalidate()
                countdown = nil
                startLive()
            }
        }
    }
    
    func startLive() {
        isLive = true
        viewerCount = Int.random(in: 1...5)
        liveSessionId = dataService.recordLiveStart()
        // Simulate viewer growth
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            viewerCount += Int.random(in: 0...3)
            if let id = liveSessionId { dataService.recordLiveUpdate(sessionId: id, peakViewers: viewerCount) }
        }
        // Simulate live chat
        Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { _ in
            appendChat(randomMessage())
        }
    }
    
    func endLive() {
        isLive = false
        if let id = liveSessionId { dataService.recordLiveEnd(sessionId: id) }
        dismiss()
    }
    
    func appendChat(_ text: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            chatMessages.append(text)
        }
        if let id = liveSessionId { dataService.recordLiveUpdate(sessionId: id, messagesIncrement: 1) }
    }
    
    func randomMessage() -> String {
        let names = ["Alex", "Sam", "PandaLover", "TechGuru", "Jane", "Mike"]
        let texts = ["🔥", "So cool!", "Where are you streaming from?", "Love this!", "👏👏", "Hi!", "Nice 🤩"]
        return "\(names.randomElement() ?? "User"): \(texts.randomElement() ?? "Nice!")"
    }
    
    func captureSnapshot() {
        PermissionsManager.shared.requestPhotoLibrary { granted in
            guard granted else { return }
            cameraController.capturePhoto { image in
                guard let image else { return }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }) { success, _ in
                    if success { appendChat("System: Snapshot saved to Photos") }
                }
            }
        }
    }
}

