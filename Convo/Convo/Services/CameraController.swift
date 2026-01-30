//
//  CameraController.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import AVFoundation
import UIKit

final class CameraController: NSObject, ObservableObject {
    enum CameraPosition { case front, back }
    
    private let session = AVCaptureSession()
    private var videoInput: AVCaptureDeviceInput?
    private let photoOutput = AVCapturePhotoOutput()
    
    private(set) var previewLayer: AVCaptureVideoPreviewLayer?
    private(set) var currentPosition: CameraPosition = .front
    private var currentFlashMode: AVCaptureDevice.FlashMode = .off
    
    func configure(in view: UIView) {
        session.beginConfiguration()
        session.sessionPreset = .high
        
        // Input
        if let input = makeInput(for: currentPosition) {
            if session.canAddInput(input) { session.addInput(input); videoInput = input }
        }
        
        // Output
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
        
        // Preview
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.insertSublayer(layer, at: 0)
        previewLayer = layer
        
        session.commitConfiguration()
        session.startRunning()
    }
    
    func flipCamera() {
        guard let currentInput = videoInput else { return }
        session.beginConfiguration()
        session.removeInput(currentInput)
        currentPosition = (currentPosition == .front) ? .back : .front
        if let input = makeInput(for: currentPosition), session.canAddInput(input) {
            session.addInput(input)
            videoInput = input
        } else {
            // revert
            if session.canAddInput(currentInput) { session.addInput(currentInput) }
        }
        session.commitConfiguration()
    }
    
    func toggleTorch() {
        guard let device = videoInput?.device, device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            device.torchMode = device.torchMode == .on ? .off : .on
            device.unlockForConfiguration()
        } catch {}
    }
    
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = currentFlashMode
        photoOutput.capturePhoto(with: settings, delegate: PhotoDelegate(completion: completion))
    }
    
    func setFlashMode(_ mode: AVCaptureDevice.FlashMode) {
        currentFlashMode = mode
    }
    
    func startSession() {
        if !session.isRunning {
            session.startRunning()
        }
    }
    
    func stopSession() {
        if session.isRunning {
            session.stopRunning()
        }
    }
    
    private func makeInput(for position: CameraPosition) -> AVCaptureDeviceInput? {
        let preferred: AVCaptureDevice.Position = (position == .front) ? .front : .back
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: preferred) else { return nil }
        return try? AVCaptureDeviceInput(device: device)
    }
}

private final class PhotoDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    let completion: (UIImage?) -> Void
    init(completion: @escaping (UIImage?) -> Void) { self.completion = completion }
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil, let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else {
            completion(nil); return
        }
        completion(image)
    }
}


