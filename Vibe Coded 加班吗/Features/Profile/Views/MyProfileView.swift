//
//  MyProfileView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI
import PhotosUI

/// View for displaying and editing the current user's profile
struct MyProfileView: View {
    
    @StateObject private var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showSettings = false
    
    init(user: User, authService: AuthService) {
        _viewModel = StateObject(
            wrappedValue: ProfileViewModel(user: user, authService: authService)
        )
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Avatar section
                    avatarSection
                    
                    // Edit form
                    editForm
                    
                    // All-time statistics
                    statsSection
                    
                    // Save button
                    if viewModel.hasChanges {
                        saveButton
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
            .dismissKeyboardInteractively()
            .simultaneousGesture(
                TapGesture().onEnded {
                    hideKeyboard()
                }
            )
            .navigationTitle("我的资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                
                // Keyboard dismiss button
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        hideKeyboard()
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(
                    user: viewModel.user,
                    onLogout: {
                        viewModel.logout()
                    },
                    onDeleteAccount: {
                        Task {
                            await viewModel.deleteAccount()
                        }
                    }
                )
            }
            .alert("保存成功", isPresented: .constant(viewModel.successMessage != nil)) {
                Button("确定") {
                    viewModel.clearMessages()
                }
            } message: {
                if let message = viewModel.successMessage {
                    Text(message)
                }
            }
            .alert("错误", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("确定") {
                    viewModel.clearMessages()
                }
            } message: {
                if let message = viewModel.errorMessage {
                    Text(message)
                }
            }
            .overlay {
                if viewModel.isSaving {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        
                        VStack(spacing: 16) {
                            ProgressView()
                                .tint(.white)
                            
                            Text(viewModel.isUploadingAvatar ? "上传头像中..." : "保存中...")
                                .foregroundColor(.white)
                                .font(.subheadline)
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                        )
                    }
                }
            }
            .onAppear {
                Task {
                    await viewModel.refreshUserData()
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var avatarSection: some View {
        VStack(spacing: 16) {
            ZStack(alignment: .bottomTrailing) {
                // Avatar display
                avatarDisplay
                
                // Photo picker button
                PhotosPicker(
                    selection: $viewModel.selectedPhotoItem,
                    matching: .images
                ) {
                    Circle()
                        .fill(Constants.Colors.primary)
                        .frame(width: 36, height: 36)
                        .overlay {
                            Image(systemName: "camera.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 16))
                        }
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                }
            }
            .onChange(of: viewModel.selectedPhotoItem) { _, _ in
                Task {
                    await viewModel.loadSelectedPhoto()
                }
            }
            
            Text("点击相机图标更换头像")
                .font(.caption)
                .foregroundColor(Constants.Colors.textSecondary)
        }
    }
    
    @ViewBuilder
    private var avatarDisplay: some View {
        ZStack {
            if let avatarImage = viewModel.avatarImage {
                // Show newly selected image
                Image(uiImage: avatarImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
            } else if let avatarURL = viewModel.user.avatarURL,
                      let url = URL(string: avatarURL) {
                // Show existing avatar
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        defaultAvatar
                    @unknown default:
                        defaultAvatar
                    }
                }
                .frame(width: 120, height: 120)
                .clipShape(Circle())
            } else {
                // Show default avatar
                defaultAvatar
            }
        }
        .overlay(
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Constants.Colors.primary, Constants.Colors.accent],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
        )
        .shadow(color: Constants.Colors.primary.opacity(0.3), radius: 10, x: 0, y: 5)
    }
    
    private var defaultAvatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [Constants.Colors.primary, Constants.Colors.accent],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 120, height: 120)
            .overlay(
                Text(viewModel.displayName.prefix(1).uppercased())
                    .font(.system(size: 48))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            )
    }
    
    private var editForm: some View {
        VStack(spacing: 20) {
            // Display Name
            VStack(alignment: .leading, spacing: 8) {
                Text("昵称")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                TextField("输入昵称", text: $viewModel.displayName)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }
            
            // Bio
            VStack(alignment: .leading, spacing: 8) {
                Text("个人简介")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                TextField("写点什么...", text: $viewModel.bio, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6)
                    .autocorrectionDisabled()
            }
            
            // Phone number (read-only)
            VStack(alignment: .leading, spacing: 8) {
                Text("手机号")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                Text(viewModel.user.phoneNumber)
                    .font(.body)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Constants.Colors.cardBackground)
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal)
    }
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("全部统计")
                .font(.title3)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(viewModel.allTimeStats) { stat in
                    statCard(stat)
                }
            }
            .padding(.horizontal)
        }
        .padding(.top, 8)
    }
    
    private func statCard(_ stat: StatItem) -> some View {
        VStack(spacing: 12) {
            Text(stat.icon)
                .font(.system(size: 36))
            
            Text(stat.value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.primary)
            
            Text(stat.title)
                .font(.caption)
                .foregroundColor(Constants.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
    }
    
    private var saveButton: some View {
        VStack(spacing: 12) {
            Button {
                Task {
                    await viewModel.saveProfile()
                }
            } label: {
                Text("保存更改")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Constants.Colors.primary)
                    .cornerRadius(Constants.UI.cornerRadius)
            }
            .disabled(viewModel.isSaving)
            
            Button("取消") {
                viewModel.discardChanges()
            }
            .font(.subheadline)
            .foregroundColor(Constants.Colors.textSecondary)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

// MARK: - Preview

#Preview {
    MyProfileView(
        user: User(
            id: "user1",
            displayName: "张三",
            phoneNumber: "+86 138 0000 0000",
            bio: "努力加班，努力生活 💼"
        ),
        authService: AuthService()
    )
}
