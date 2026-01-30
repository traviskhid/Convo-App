//
//  VoiceMessageRecorderView.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import SwiftUI

/// View for recording voice messages with animated waveform
struct VoiceMessageRecorderView: View {
    @ObservedObject var voiceService: VoiceMessageService
    @Binding var isPresented: Bool
    let onSend: (String, TimeInterval) -> Void
    
    @State private var waveformAmplitudes: [CGFloat] = Array(repeating: 0.3, count: 30)
    @State private var animationTimer: Timer?
    
    var body: some View {
        VStack(spacing: 20) {
            // Recording indicator
            HStack {
                Circle()
                    .fill(Color.red)
                    .frame(width: 12, height: 12)
                    .opacity(voiceService.isRecording ? 1 : 0)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: voiceService.isRecording)
                
                Text("Recording...")
                    .font(.headline)
                    .foregroundColor(.red)
            }
            
            // Waveform visualization
            HStack(alignment: .center, spacing: 3) {
                ForEach(0..<waveformAmplitudes.count, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.blue)
                        .frame(width: 3, height: waveformAmplitudes[index] * 60)
                        .animation(.easeInOut(duration: 0.1), value: waveformAmplitudes[index])
                }
            }
            .frame(height: 80)
            
            // Duration display
            Text(voiceService.formatDuration(voiceService.recordingDuration))
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
            
            // Control buttons
            HStack(spacing: 40) {
                // Cancel button
                Button(action: {
                    voiceService.cancelRecording()
                    stopWaveformAnimation()
                    isPresented = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                }
                
                // Send button
                Button(action: {
                    voiceService.stopRecording { path, duration in
                        if let path = path, let duration = duration {
                            onSend(path, duration)
                        }
                        stopWaveformAnimation()
                        isPresented = false
                    }
                }) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.green)
                }
            }
            .padding(.top, 20)
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.2), radius: 20)
        )
        .onAppear {
            startWaveformAnimation()
        }
        .onDisappear {
            stopWaveformAnimation()
        }
    }
    
    private func startWaveformAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            withAnimation {
                for i in 0..<waveformAmplitudes.count {
                    waveformAmplitudes[i] = CGFloat.random(in: 0.2...1.0)
                }
            }
        }
    }
    
    private func stopWaveformAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
}

/// View for playing voice messages
struct VoiceMessagePlayerView: View {
    let voiceURL: String
    let duration: TimeInterval
    @ObservedObject var voiceService: VoiceMessageService
    
    @State private var isCurrentlyPlaying = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Play/Pause button
            Button(action: {
                if isCurrentlyPlaying {
                    voiceService.pausePlayback()
                    isCurrentlyPlaying = false
                } else {
                    if voiceService.playbackProgress == 0 {
                        voiceService.playVoiceMessage(from: voiceURL)
                    } else {
                        voiceService.resumePlayback()
                    }
                    isCurrentlyPlaying = true
                }
            }) {
                Image(systemName: isCurrentlyPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.blue)
            }
            
            // Waveform/Progress
            VStack(alignment: .leading, spacing: 4) {
                // Simple waveform visualization
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background waveform
                        HStack(spacing: 2) {
                            ForEach(0..<30, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 2, height: CGFloat.random(in: 8...20))
                            }
                        }
                        
                        // Progress overlay
                        Rectangle()
                            .fill(Color.blue.opacity(0.3))
                            .frame(width: geometry.size.width * CGFloat(voiceService.playbackProgress))
                    }
                }
                .frame(height: 24)
                
                // Time display
                HStack {
                    Text(voiceService.formatDuration(isCurrentlyPlaying ? voiceService.currentPlaybackTime : 0))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(voiceService.formatDuration(duration))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
        .onChange(of: voiceService.isPlaying) { newValue in
            if !newValue && isCurrentlyPlaying {
                isCurrentlyPlaying = false
            }
        }
    }
}
