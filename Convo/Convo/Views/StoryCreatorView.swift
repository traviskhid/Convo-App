//
//  StoryCreatorView.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import SwiftUI
import PhotosUI

/// View for creating and posting new stories
struct StoryCreatorView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var storyService = StoryService.shared
    @StateObject private var mediaService = MediaPickerService.shared
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var storyText = ""
    @State private var isPosting = false
    
    var body: some View {
        NavigationView {
            VStack {
                if let image = selectedImage {
                    // Preview Mode
                    VStack {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 400)
                            .cornerRadius(12)
                            .padding()
                        
                        TextField("Add a caption...", text: $storyText)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)
                        
                        Spacer()
                        
                        Button(action: postStory) {
                            if isPosting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Share to Story")
                                    .fontWeight(.bold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding()
                        .disabled(isPosting)
                    }
                } else {
                    // Selection Mode
                    VStack(spacing: 20) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("Create a Story")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            Label("Select from Gallery", systemImage: "photo.on.rectangle")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        Button(action: {
                            // Camera functionality would go here
                        }) {
                            Label("Take Photo", systemImage: "camera")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color(.systemGray5))
                                .foregroundColor(.primary)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("New Story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onChange(of: selectedItem) { newItem in
                Task {
                    if let newItem = newItem,
                       let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            self.selectedImage = image
                        }
                    }
                }
            }
        }
    }
    
    private func postStory() {
        guard let image = selectedImage else { return }
        
        isPosting = true
        
        // Simulate processing and uploading
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // In a real app, we would upload the image and get a URL
            // For now, we'll just use a placeholder or local path
            
            mediaService.processSelectedImage(image) { path, _, _ in
                if let path = path {
                    _ = storyService.createStory(
                        user: "You",
                        imageURL: "photo.fill", // Using system image for mock display
                        text: storyText.isEmpty ? nil : storyText
                    )
                    
                    isPosting = false
                    dismiss()
                }
            }
        }
    }
}
