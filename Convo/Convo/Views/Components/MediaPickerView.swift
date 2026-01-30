//
//  MediaPickerView.swift
//  Convo
//
//  Created by Assistant on 07/10/2025.
//

import SwiftUI
import AVFoundation

struct MediaPickerView: View {
    @State private var selectedImages: [UIImage] = []
    @State private var showCamera = false
    @State private var showImagePicker = false
    @State private var showPreview = false
    @State private var isUploading = false
    @State private var uploadProgress: Double = 0.0
    @State private var selectedMediaType: MediaType = .photo
    
    @Environment(\.dismiss) private var dismiss
    
    enum MediaType: String, CaseIterable {
        case photo = "photo"
        case video = "video"
        case both = "both"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Text("Add Media")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    if !selectedImages.isEmpty {
                        Button("Next") {
                            showPreview = true
                        }
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                    } else {
                        Text("Next")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                
                // Media Type Selector
                Picker("Media Type", selection: $selectedMediaType) {
                    Text("Photos").tag(MediaType.photo)
                    Text("Videos").tag(MediaType.video)
                    Text("Both").tag(MediaType.both)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .padding(.bottom)
                
                if selectedImages.isEmpty {
                    // Empty State
                    VStack(spacing: 24) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("Choose Media")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Select photos or videos to share")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        // Action Buttons
                        VStack(spacing: 16) {
                            // Camera Button
                            Button(action: {
                                showCamera = true
                            }) {
                                HStack {
                                    Image(systemName: "camera.fill")
                                    Text("Take Photo/Video")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(12)
                            }
                            
                            // Photo Library Button
                            Button(action: {
                                showImagePicker = true
                            }) {
                                HStack {
                                    Image(systemName: "photo.on.rectangle")
                                    Text("Choose from Library")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Selected Media Grid
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                            ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                                MediaThumbnailView(
                                    image: image,
                                    index: index,
                                    onRemove: {
                                        selectedImages.remove(at: index)
                                    }
                                )
                            }
                        }
                        .padding()
                    }
                }
                
                Spacer()
            }
            .navigationBarHidden(true)
        }
        .onChange(of: showImagePicker) { isShowing in
            if isShowing {
                loadSelectedImages()
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraView { capturedImage in
                if let image = capturedImage {
                    selectedImages.append(image)
                }
            }
        }
        .sheet(isPresented: $showPreview) {
            PreviewView(
                images: selectedImages,
                onUpload: uploadMedia,
                isUploading: $isUploading,
                uploadProgress: $uploadProgress
            )
        }
    }
    
    private func loadSelectedImages() {
        // Simulate loading images from photo library
        // In a real app, this would use UIImagePickerController or PhotosUI
        selectedImages.removeAll()
    }
    
    private func uploadMedia() {
        isUploading = true
        uploadProgress = 0.0
        
        // Simulate upload progress
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            uploadProgress += 0.1
            if uploadProgress >= 1.0 {
                timer.invalidate()
                isUploading = false
                dismiss()
            }
        }
    }
}

struct MediaThumbnailView: View {
    let image: UIImage
    let index: Int
    let onRemove: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.white)
                    .background(Color.black.opacity(0.6))
                    .clipShape(Circle())
            }
            .offset(x: 8, y: -8)
        }
    }
}

struct MediaPreviewView: View {
    let images: [UIImage]
    let onUpload: () -> Void
    @Binding var isUploading: Bool
    @Binding var uploadProgress: Double
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Preview Grid
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }
                
                // Upload Progress
                if isUploading {
                    VStack(spacing: 12) {
                        ProgressView(value: uploadProgress)
                            .progressViewStyle(LinearProgressViewStyle())
                        
                        Text("Uploading... \(Int(uploadProgress * 100))%")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                }
                
                // Upload Button
                Button(action: onUpload) {
                    HStack {
                        if isUploading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "icloud.and.arrow.up")
                        }
                        Text(isUploading ? "Uploading..." : "Upload \(images.count) items")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isUploading ? Color.gray : Color.blue)
                    .cornerRadius(12)
                }
                .disabled(isUploading)
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct CameraCaptureView: View {
    @StateObject private var cameraController = CameraController()
    @State private var capturedImage: UIImage?
    @State private var isCapturing = false
    @State private var flashMode: AVCaptureDevice.FlashMode = .off
    
    let onCapture: (UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Camera Preview
            CameraPreviewView(controller: cameraController)
                .ignoresSafeArea()
            
            // Overlay Controls
            VStack {
                // Top Controls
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
                }
                .padding()
                
                Spacer()
                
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
                    
                    // Capture Button
                    Button(action: takePhoto) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 80, height: 80)
                            
                            Circle()
                                .stroke(Color.black, lineWidth: 4)
                                .frame(width: 70, height: 70)
                        }
                    }
                    .scaleEffect(isCapturing ? 0.9 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: isCapturing)
                    
                    // Flip Camera Button
                    Button(action: flipCamera) {
                        Image(systemName: "camera.rotate")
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
    }
    
    private func takePhoto() {
        isCapturing = true
        
        cameraController.capturePhoto { image in
            DispatchQueue.main.async {
                isCapturing = false
                if let capturedImage = image {
                    // In a real app, you'd get the captured image here
                    onCapture(capturedImage)
                    dismiss()
                } else {
                    print("Photo capture failed or no image returned.")
                    onCapture(nil) // Indicate failure or no image
                }
            }
        }
    }
    
    private func toggleFlash() {
        flashMode = flashMode == .off ? .on : .off
        cameraController.setFlashMode(flashMode)
    }
    
    private func flipCamera() {
        cameraController.flipCamera()
    }
}

// MARK: - Supporting Views
struct CameraView: View {
    let onImageCaptured: (UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Camera View")
                    .font(.title)
                Text("Camera functionality would be implemented here")
                    .foregroundColor(.secondary)
                Button("Capture Image") {
                    // Simulate capturing an image
                    onImageCaptured(UIImage(systemName: "photo"))
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Camera")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct PreviewView: View {
    let images: [UIImage]
    let onUpload: () -> Void
    @Binding var isUploading: Bool
    @Binding var uploadProgress: Double
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                if images.isEmpty {
                    Text("No images selected")
                        .foregroundColor(.secondary)
                } else {
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                            ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 150)
                                    .clipped()
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                    }
                }
                
                if isUploading {
                    VStack {
                        ProgressView(value: uploadProgress, total: 1.0)
                        Text("Uploading... \(Int(uploadProgress * 100))%")
                    }
                    .padding()
                } else {
                    Button("Upload") {
                        onUpload()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(images.isEmpty)
                }
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct MediaPickerView_Previews: PreviewProvider {
    static var previews: some View {
        MediaPickerView()
    }
}
