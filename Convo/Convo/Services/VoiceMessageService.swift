//
//  VoiceMessageService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation
import AVFoundation

/// Service for recording and playing voice messages
final class VoiceMessageService: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var isPlaying = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var playbackProgress: Double = 0
    @Published var currentPlaybackTime: TimeInterval = 0
    @Published var playbackDuration: TimeInterval = 0
    
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    private var recordingTimer: Timer?
    private var playbackTimer: Timer?
    private var recordingStartTime: Date?
    
    private let persistenceService = PersistenceService.shared
    
    static let shared = VoiceMessageService()
    
    private override init() {
        super.init()
        setupAudioSession()
    }
    
    // MARK: - Audio Session Setup
    
    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    // MARK: - Recording
    
    func startRecording() -> Bool {
        let filename = "voice_\(UUID().uuidString).m4a"
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("voice").appendingPathComponent(filename)
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.prepareToRecord()
            
            let success = audioRecorder?.record() ?? false
            if success {
                isRecording = true
                recordingStartTime = Date()
                recordingDuration = 0
                
                // Start timer to update recording duration
                recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                    guard let self = self, let startTime = self.recordingStartTime else { return }
                    self.recordingDuration = Date().timeIntervalSince(startTime)
                }
            }
            
            return success
        } catch {
            print("Failed to start recording: \(error)")
            return false
        }
    }
    
    func stopRecording(completion: @escaping (String?, TimeInterval?) -> Void) {
        guard let recorder = audioRecorder, isRecording else {
            completion(nil, nil)
            return
        }
        
        recorder.stop()
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        let duration = recordingDuration
        let url = recorder.url.path
        
        // Save to persistence
        if let data = try? Data(contentsOf: recorder.url) {
            let filename = recorder.url.lastPathComponent
            if let savedPath = persistenceService.saveVoiceMessage(data, filename: filename) {
                completion(savedPath, duration)
                return
            }
        }
        
        completion(url, duration)
    }
    
    func cancelRecording() {
        guard let recorder = audioRecorder, isRecording else { return }
        
        let url = recorder.url
        recorder.stop()
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        // Delete the recording file
        try? FileManager.default.removeItem(at: url)
        audioRecorder = nil
    }
    
    // MARK: - Playback
    
    func playVoiceMessage(from path: String) {
        let url = URL(fileURLWithPath: path)
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            
            isPlaying = true
            playbackDuration = audioPlayer?.duration ?? 0
            currentPlaybackTime = 0
            playbackProgress = 0
            
            // Start timer to update playback progress
            playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                guard let self = self, let player = self.audioPlayer else { return }
                self.currentPlaybackTime = player.currentTime
                self.playbackProgress = player.currentTime / player.duration
            }
        } catch {
            print("Failed to play voice message: \(error)")
        }
    }
    
    func pausePlayback() {
        audioPlayer?.pause()
        isPlaying = false
        playbackTimer?.invalidate()
        playbackTimer = nil
    }
    
    func resumePlayback() {
        audioPlayer?.play()
        isPlaying = true
        
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.audioPlayer else { return }
            self.currentPlaybackTime = player.currentTime
            self.playbackProgress = player.currentTime / player.duration
        }
    }
    
    func stopPlayback() {
        audioPlayer?.stop()
        isPlaying = false
        playbackTimer?.invalidate()
        playbackTimer = nil
        currentPlaybackTime = 0
        playbackProgress = 0
    }
    
    func seekTo(time: TimeInterval) {
        audioPlayer?.currentTime = time
        currentPlaybackTime = time
        playbackProgress = time / (audioPlayer?.duration ?? 1)
    }
    
    // MARK: - Utility
    
    func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func generateWaveformData(from path: String) -> [Float] {
        // Simplified waveform generation
        // In a real app, you'd analyze the audio file to generate accurate waveform data
        var waveform: [Float] = []
        for _ in 0..<50 {
            waveform.append(Float.random(in: 0.2...1.0))
        }
        return waveform
    }
}

// MARK: - AVAudioRecorderDelegate

extension VoiceMessageService: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            print("Recording failed")
        }
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        print("Recording error: \(error?.localizedDescription ?? "Unknown error")")
    }
}

// MARK: - AVAudioPlayerDelegate

extension VoiceMessageService: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
        playbackTimer?.invalidate()
        playbackTimer = nil
        currentPlaybackTime = 0
        playbackProgress = 0
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("Playback error: \(error?.localizedDescription ?? "Unknown error")")
        isPlaying = false
    }
}
