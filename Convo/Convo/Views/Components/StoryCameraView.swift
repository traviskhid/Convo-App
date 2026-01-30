//
//  StoryCameraView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI
import AVFoundation

struct StoryCameraView: View {
    @StateObject private var cameraController = CameraController()
    @State private var isRecording = false
    @State private var recordingDuration: TimeInterval = 0
    @State private var maxDuration: TimeInterval = 15.0
    @State private var showFilters = false
    @State private var selectedFilter = "None"
    @State private var flashMode: AVCaptureDevice.FlashMode = .off
    @State private var isFrontCamera = true
    
    @Environment(\.dismiss) private var dismiss
    
    private let filters = ["None", "Vintage", "B&W", "Sepia", "Cool", "Warm", "Dramatic"]
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Camera Preview
            CameraPreviewView(controller: cameraController)
                .ignoresSafeArea()
            
            // Top Controls
            VStack {
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(20)
                    
                    Spacer()
                    
                    // Flash Toggle
                    Button(action: toggleFlash) {
                        Image(systemName: flashMode == .off ? "bolt.slash" : "bolt")
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(20)
                    }
                    
                    // Flip Camera
                    Button(action: flipCamera) {
                        Image(systemName: "camera.rotate")
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(20)
                    }
                }
                .padding()
                
                Spacer()
                
                // Progress Bar
                if isRecording {
                    ProgressView(value: recordingDuration, total: maxDuration)
                        .progressViewStyle(LinearProgressViewStyle(tint: .white))
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                }
                
                // Bottom Controls
                HStack(spacing: 40) {
                    // Gallery Button
                    Button(action: {
                        // Open photo library
                    }) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Image(systemName: "photo.on.rectangle")
                                    .foregroundColor(.white)
                            )
                    }
                    
                    // Record Button
                    Button(action: toggleRecording) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 80, height: 80)
                            
                            if isRecording {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.red)
                                    .frame(width: 30, height: 30)
                            } else {
                                Circle()
                                    .stroke(Color.black, lineWidth: 4)
                                    .frame(width: 70, height: 70)
                            }
                        }
                    }
                    .scaleEffect(isRecording ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: isRecording)
                    
                    // Filters Button
                    Button(action: {
                        showFilters = true
                    }) {
                        Image(systemName: "camera.filters")
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(20)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            cameraController.startSession()
        }
        .onDisappear {
            cameraController.stopSession()
        }
        .onReceive(timer) { _ in
            if isRecording {
                recordingDuration += 0.1
                if recordingDuration >= maxDuration {
                    stopRecording()
                }
            }
        }
        .sheet(isPresented: $showFilters) {
            FilterSelectionView(selectedFilter: $selectedFilter, filters: filters)
        }
    }
    
    private func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        isRecording = true
        recordingDuration = 0
        // Start video recording
    }
    
    private func stopRecording() {
        isRecording = false
        // Stop video recording and save
        dismiss()
    }
    
    private func toggleFlash() {
        flashMode = flashMode == .off ? .on : .off
        cameraController.setFlashMode(flashMode)
    }
    
    private func flipCamera() {
        isFrontCamera.toggle()
        cameraController.flipCamera()
    }
}

struct StoryCarouselView: View {
    let stories: [Story]
    @State private var currentIndex = 0
    @State private var progress: Double = 0.0
    @State private var isPaused = false
    @State private var showControls = true
    
    @Environment(\.dismiss) private var dismiss
    
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    private let storyDuration: TimeInterval = 5.0
    
    var body: some View {
        ZStack {
            // Story Content
            if currentIndex < stories.count {
                StoryContentView(story: stories[currentIndex])
                    .ignoresSafeArea()
            }
            
            // Progress Indicators
            VStack {
                HStack(spacing: 4) {
                    ForEach(0..<stories.count, id: \.self) { index in
                        ProgressBar(
                            progress: index < currentIndex ? 1.0 : (index == currentIndex ? progress : 0.0),
                            isActive: index == currentIndex
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 50)
                
                Spacer()
            }
            
            // Controls Overlay
            if showControls {
                VStack {
                    // Top Bar
                    HStack {
                        Button("Close") {
                            dismiss()
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(20)
                        
                        Spacer()
                        
                        // Story Info
                        HStack {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 32, height: 32)
                            
                            VStack(alignment: .leading) {
                                Text(stories[currentIndex].user)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Bottom Controls
                    HStack {
                        // Previous Story
                        Button(action: previousStory) {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                        
                        // Pause/Resume
                        Button(action: {
                            isPaused.toggle()
                        }) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black.opacity(0.5))
                                .cornerRadius(25)
                        }
                        
                        // Next Story
                        Button(action: nextStory) {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .frame(height: 200)
                }
            }
        }
        .onTapGesture {
            showControls.toggle()
        }
        .onReceive(timer) { _ in
            if !isPaused {
                progress += 0.1 / storyDuration
                if progress >= 1.0 {
                    nextStory()
                }
            }
        }
        .onAppear {
            startStoryTimer()
        }
    }
    
    private func startStoryTimer() {
        progress = 0.0
    }
    
    private func nextStory() {
        if currentIndex < stories.count - 1 {
            currentIndex += 1
            startStoryTimer()
        } else {
            dismiss()
        }
    }
    
    private func previousStory() {
        if currentIndex > 0 {
            currentIndex -= 1
            startStoryTimer()
        }
    }
}

struct StoryContentView: View {
    let story: Story
    
    var body: some View {
        ZStack {
            // Background Image/Video
            AsyncImage(url: URL(string: story.imageURL)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
            }
            
            // Story Text Overlay
            if let text = story.text, !text.isEmpty {
                VStack {
                    Spacer()
                    
                    Text(text)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.3))
                        )
                        .padding()
                }
            }
        }
    }
}

struct ProgressBar: View {
    let progress: Double
    let isActive: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 3)
                
                Rectangle()
                    .fill(Color.white)
                    .frame(width: geometry.size.width * progress, height: 3)
                    .animation(.linear(duration: 0.1), value: progress)
            }
            .cornerRadius(1.5)
        }
        .frame(height: 3)
    }
}

struct StoryCameraView_Previews: PreviewProvider {
    static var previews: some View {
        StoryCameraView()
    }
}
