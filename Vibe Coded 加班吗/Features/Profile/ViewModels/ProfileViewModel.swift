//
//  ProfileViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//  Updated: Fetches aggregated stats from User model
//

import Foundation
import SwiftUI
import Combine
import PhotosUI

/// ViewModel for managing user profile
@MainActor
class ProfileViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var user: User
    @Published var displayName: String = ""
    @Published var bio: String = ""
    @Published var selectedPhotoItem: PhotosPickerItem?
    @Published var avatarImage: UIImage?
    
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var isUploadingAvatar = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    
    @Published var allTimeStats: [StatItem] = []
    @Published var showDeleteConfirmation = false
    @Published var showLogoutConfirmation = false
    
    // MARK: - Services
    
    private let userRepository: UserRepositoryProtocol
    private let storageService: StorageServiceProtocol
    private let authService: AuthService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    
    var hasChanges: Bool {
        displayName != user.displayName ||
        bio != (user.bio ?? "") ||
        avatarImage != nil
    }
    
    // MARK: - Initialization
    
    init(
        user: User,
        userRepository: UserRepositoryProtocol = FirebaseUserRepository(),
        storageService: StorageServiceProtocol = FirebaseStorageService(),
        authService: AuthService
    ) {
        self.user = user
        self.userRepository = userRepository
        self.storageService = storageService
        self.authService = authService
        
        // Initialize form fields
        self.displayName = user.displayName
        self.bio = user.bio ?? ""
        
        // Load statistics from user model
        updateStatsFromUser()
        
        // Observe auth service for user updates
        setupAuthObserver()
        
        // Also refresh from server
        Task {
            await refreshUserData()
        }
    }
    
    // MARK: - Auth Observer
    
    /// Set up observer for auth service user changes
    private func setupAuthObserver() {
        authService.$authState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] authState in
                guard let self = self else { return }
                
                if case .authenticated(let updatedUser) = authState {
                    // Only update if the stats have changed
                    if updatedUser.totalCheckIns != self.user.totalCheckIns ||
                       updatedUser.currentStreak != self.user.currentStreak ||
                       updatedUser.longestStreak != self.user.longestStreak ||
                       updatedUser.groupCount != self.user.groupCount {
                        
                        print("✅ [ProfileViewModel] Detected user stats update from AuthService")
                        self.user = updatedUser
                        
                        // Update form fields only if not currently editing
                        if !self.hasChanges {
                            self.displayName = updatedUser.displayName
                            self.bio = updatedUser.bio ?? ""
                        }
                        
                        self.updateStatsFromUser()
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Stats Management
    
    /// Update stats display from user model
    private func updateStatsFromUser() {
        allTimeStats = [
            StatItem(title: "总加班天数", value: "\(user.totalCheckIns)", icon: "💼"),
            StatItem(title: "当前连击", value: "\(user.currentStreak)", icon: "🔥"),
            StatItem(title: "最长连击", value: "\(user.longestStreak)", icon: "🏆"),
            StatItem(title: "加入群组", value: "\(user.groupCount)", icon: "👥")
        ]
        print("📊 [ProfileViewModel] Stats updated: CheckIns=\(user.totalCheckIns), Streak=\(user.currentStreak), Groups=\(user.groupCount)")
    }
    
    /// Refresh user data from server
    func refreshUserData() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            if let updatedUser = try await userRepository.getUser(id: user.id) {
                user = updatedUser
                updateStatsFromUser()
                print("✅ [ProfileViewModel] Refreshed user data: total=\(user.totalCheckIns), streak=\(user.currentStreak), groups=\(user.groupCount)")
            }
        } catch {
            print("❌ [ProfileViewModel] Error refreshing user data: \(error)")
        }
    }
    
    /// Load all-time statistics for the user (legacy - now uses user model)
    func loadAllTimeStats() async {
        await refreshUserData()
    }
    
    // MARK: - Profile Management
    
    /// Save profile changes
    func saveProfile() async {
        guard hasChanges else { return }
        
        isSaving = true
        errorMessage = nil
        successMessage = nil
        
        do {
            var updatedUser = user
            
            // Upload avatar if changed
            if let avatarImage = avatarImage {
                isUploadingAvatar = true
                
                // Delete old avatar if exists
                if let oldAvatarURL = user.avatarURL {
                    try? await storageService.deleteAvatar(url: oldAvatarURL)
                }
                
                // Upload new avatar
                let newAvatarURL = try await storageService.uploadAvatar(
                    image: avatarImage,
                    userId: user.id
                )
                updatedUser.avatarURL = newAvatarURL
                
                isUploadingAvatar = false
            }
            
            // Update other fields
            updatedUser.displayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
            updatedUser.bio = bio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : bio.trimmingCharacters(in: .whitespacesAndNewlines)
            updatedUser.updatedAt = Date()
            
            // Save to Firestore
            try await userRepository.updateUser(updatedUser)
            
            // Update local state
            user = updatedUser
            avatarImage = nil
            selectedPhotoItem = nil
            
            successMessage = "个人资料已更新"
            
            // Update auth service
            await authService.checkAuthState()
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isSaving = false
    }
    
    /// Load selected photo from PhotosPicker
    func loadSelectedPhoto() async {
        guard let item = selectedPhotoItem else { return }
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                errorMessage = "无法加载图片"
                return
            }
            
            avatarImage = image
            
        } catch {
            errorMessage = "加载图片失败: \(error.localizedDescription)"
        }
    }
    
    /// Discard changes
    func discardChanges() {
        displayName = user.displayName
        bio = user.bio ?? ""
        avatarImage = nil
        selectedPhotoItem = nil
        errorMessage = nil
        successMessage = nil
    }
    
    // MARK: - Account Management
    
    /// Logout current user
    func logout() {
        do {
            try authService.signOut()
        } catch {
            errorMessage = "退出登录失败: \(error.localizedDescription)"
        }
    }
    
    /// Delete user account
    func deleteAccount() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Delete avatar from storage if exists
            if let avatarURL = user.avatarURL {
                try? await storageService.deleteAvatar(url: avatarURL)
            }
            
            // Delete account from auth service
            try await authService.deleteAccount()
            
        } catch {
            errorMessage = "删除账号失败: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Clear messages
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
}

// MARK: - Stat Item Model

struct StatItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let icon: String
}
