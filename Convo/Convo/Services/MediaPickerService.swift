//
//  MediaPickerService.swift
//  Convo
//
//  Created by Assistant on 26/11/2025.
//

import Foundation
import SwiftUI
import PhotosUI
import UIKit

/// Service for picking and managing media (photos/videos)
final class MediaPickerService: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var selectedVideoURL: URL?
    @Published var isLoading = false
    
    private let persistenceService = PersistenceService.shared
    
    static let shared = MediaPickerService()
    
    private init() {}
    
    // MARK: - Image Processing
    
    func processSelectedImage(_ image: UIImage, completion: @escaping (String?, CGFloat, CGFloat) -> Void) {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // Compress image
            let compressedImage = self.compressImage(image, maxSizeKB: 500)
            
            // Save to persistence
            if let imageData = compressedImage.jpegData(compressionQuality: 0.8) {
                let filename = "image_\(UUID().uuidString).jpg"
                if let savedPath = self.persistenceService.saveMedia(imageData, filename: filename, type: "media") {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        completion(savedPath, compressedImage.size.width, compressedImage.size.height)
                    }
                    return
                }
            }
            
            DispatchQueue.main.async {
                self.isLoading = false
                completion(nil, 0, 0)
            }
        }
    }
    
    func processSelectedVideo(_ url: URL, completion: @escaping (String?, String?) -> Void) {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let videoData = try Data(contentsOf: url)
                let filename = "video_\(UUID().uuidString).mp4"
                
                if let savedPath = self.persistenceService.saveMedia(videoData, filename: filename, type: "media") {
                    // Generate thumbnail
                    let thumbnail = self.generateVideoThumbnail(from: url)
                    var thumbnailPath: String?
                    
                    if let thumbnail = thumbnail, let thumbnailData = thumbnail.jpegData(compressionQuality: 0.7) {
                        let thumbFilename = "thumb_\(UUID().uuidString).jpg"
                        thumbnailPath = self.persistenceService.saveMedia(thumbnailData, filename: thumbFilename, type: "media")
                    }
                    
                    DispatchQueue.main.async {
                        self.isLoading = false
                        completion(savedPath, thumbnailPath)
                    }
                    return
                }
            } catch {
                print("Error processing video: \(error)")
            }
            
            DispatchQueue.main.async {
                self.isLoading = false
                completion(nil, nil)
            }
        }
    }
    
    // MARK: - Image Compression
    
    private func compressImage(_ image: UIImage, maxSizeKB: Int) -> UIImage {
        let maxBytes = maxSizeKB * 1024
        var compression: CGFloat = 1.0
        var imageData = image.jpegData(compressionQuality: compression)
        
        while let data = imageData, data.count > maxBytes && compression > 0.1 {
            compression -= 0.1
            imageData = image.jpegData(compressionQuality: compression)
        }
        
        // If still too large, resize the image
        if let data = imageData, data.count > maxBytes {
            let ratio = sqrt(CGFloat(maxBytes) / CGFloat(data.count))
            let newSize = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
            return resizeImage(image, to: newSize)
        }
        
        return image
    }
    
    private func resizeImage(_ image: UIImage, to size: CGSize) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: size))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext() ?? image
        UIGraphicsEndImageContext()
        return resizedImage
    }
    
    // MARK: - Video Thumbnail
    
    private func generateVideoThumbnail(from url: URL) -> UIImage? {
        let asset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        
        let time = CMTime(seconds: 1, preferredTimescale: 60)
        
        do {
            let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
            return UIImage(cgImage: cgImage)
        } catch {
            print("Error generating thumbnail: \(error)")
            return nil
        }
    }
    
    // MARK: - File Validation
    
    func validateImageSize(_ image: UIImage) -> Bool {
        guard let data = image.jpegData(compressionQuality: 1.0) else { return false }
        let sizeInMB = Double(data.count) / (1024 * 1024)
        return sizeInMB <= 10 // Max 10MB
    }
    
    func validateVideoSize(_ url: URL) -> Bool {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64 {
                let sizeInMB = Double(fileSize) / (1024 * 1024)
                return sizeInMB <= 50 // Max 50MB
            }
        } catch {
            print("Error validating video size: \(error)")
        }
        return false
    }
    
    func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

// MARK: - PhotosPicker Helper

import AVFoundation

struct PhotosPickerItem {
    let image: UIImage?
    let videoURL: URL?
    
    static func loadImage(from item: PhotosPickerItem) -> UIImage? {
        return item.image
    }
    
    static func loadVideo(from item: PhotosPickerItem) -> URL? {
        return item.videoURL
    }
}
