//
//  StorageService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import Foundation
import FirebaseStorage
import UIKit

/// Protocol for storage operations
protocol StorageServiceProtocol {
    func uploadAvatar(image: UIImage, userId: String) async throws -> String
    func deleteAvatar(url: String) async throws
}

/// Firebase Storage implementation
class FirebaseStorageService: StorageServiceProtocol {
    
    private let storage = Storage.storage()
    private let maxImageSize: CGFloat = 512 // Maximum dimension for avatar
    
    /// Upload user avatar to Firebase Storage
    /// - Parameters:
    ///   - image: The UIImage to upload
    ///   - userId: User ID to create unique path
    /// - Returns: Download URL string
    func uploadAvatar(image: UIImage, userId: String) async throws -> String {
        // Resize and compress image
        guard let resizedImage = resizeImage(image, maxSize: maxImageSize),
              let imageData = resizedImage.jpegData(compressionQuality: 0.8) else {
            throw StorageError.imageProcessingFailed
        }
        
        // Create reference path: avatars/{userId}/{timestamp}.jpg
        let timestamp = Int(Date().timeIntervalSince1970)
        let fileName = "\(timestamp).jpg"
        let storageRef = storage.reference()
            .child("avatars")
            .child(userId)
            .child(fileName)
        
        // Upload metadata
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        // Upload the file
        _ = try await storageRef.putDataAsync(imageData, metadata: metadata)
        
        // Get download URL
        let downloadURL = try await storageRef.downloadURL()
        
        return downloadURL.absoluteString
    }
    
    /// Delete avatar from Firebase Storage
    /// - Parameter url: The download URL of the avatar to delete
    func deleteAvatar(url: String) async throws {
        guard let storageURL = URL(string: url) else {
            throw StorageError.invalidURL
        }
        
        // Extract path from URL
        let path = storageURL.path
        let storageRef = storage.reference(withPath: path)
        
        try await storageRef.delete()
    }
    
    // MARK: - Private Helpers
    
    private func resizeImage(_ image: UIImage, maxSize: CGFloat) -> UIImage? {
        let size = image.size
        
        // Calculate new size maintaining aspect ratio
        var newSize: CGSize
        if size.width > size.height {
            let ratio = maxSize / size.width
            newSize = CGSize(width: maxSize, height: size.height * ratio)
        } else {
            let ratio = maxSize / size.height
            newSize = CGSize(width: size.width * ratio, height: maxSize)
        }
        
        // Render resized image
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

// MARK: - Storage Errors

enum StorageError: LocalizedError {
    case imageProcessingFailed
    case invalidURL
    case uploadFailed
    
    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed:
            return "无法处理图片"
        case .invalidURL:
            return "无效的图片链接"
        case .uploadFailed:
            return "上传失败，请重试"
        }
    }
}
