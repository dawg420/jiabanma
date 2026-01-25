//
//  SettingsView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// View for app settings and account management
struct SettingsView: View {
    
    let user: User
    let onLogout: () -> Void
    let onDeleteAccount: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @State private var showLogoutConfirmation = false
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationStack {
            List {
                // Account section
                Section {
                    accountInfo
                } header: {
                    Text("账号信息")
                }
                
                // Notifications section
                Section {
                    notificationToggle
                } header: {
                    Text("通知设置")
                } footer: {
                    Text("接收加班提醒和群组动态")
                }
                
                // About section
                Section {
                    appVersion
                    privacyPolicy
                    termsOfService
                } header: {
                    Text("关于")
                }
                
                // Danger zone
                Section {
                    logoutButton
                    deleteAccountButton
                } header: {
                    Text("账号操作")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog(
                "退出登录",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {
                Button("退出登录", role: .destructive) {
                    onLogout()
                    dismiss()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("确定要退出登录吗？")
            }
            .confirmationDialog(
                "删除账号",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("删除账号", role: .destructive) {
                    onDeleteAccount()
                    dismiss()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("删除账号后，您的所有数据将被永久删除，此操作无法撤销。")
            }
        }
    }
    
    // MARK: - Subviews
    
    private var accountInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Avatar
                if let avatarURL = user.avatarURL,
                   let url = URL(string: avatarURL) {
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
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                } else {
                    defaultAvatar
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.displayName)
                        .font(.headline)
                    
                    Text(user.phoneNumber)
                        .font(.subheadline)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                Spacer()
            }
        }
        .padding(.vertical, 8)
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
            .frame(width: 60, height: 60)
            .overlay(
                Text(user.displayName.prefix(1).uppercased())
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            )
    }
    
    private var notificationToggle: some View {
        Toggle(isOn: $notificationsEnabled) {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundColor(Constants.Colors.primary)
                    .frame(width: 24)
                
                Text("推送通知")
            }
        }
    }
    
    private var appVersion: some View {
        HStack {
            Image(systemName: "info.circle")
                .foregroundColor(Constants.Colors.primary)
                .frame(width: 24)
            
            Text("版本")
            
            Spacer()
            
            Text(appVersionString)
                .foregroundColor(Constants.Colors.textSecondary)
        }
    }
    
    private var privacyPolicy: some View {
        Button {
            // TODO: Open privacy policy URL
        } label: {
            HStack {
                Image(systemName: "hand.raised.fill")
                    .foregroundColor(Constants.Colors.primary)
                    .frame(width: 24)
                
                Text("隐私政策")
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(Constants.Colors.textSecondary)
                    .font(.caption)
            }
        }
    }
    
    private var termsOfService: some View {
        Button {
            // TODO: Open terms of service URL
        } label: {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(Constants.Colors.primary)
                    .frame(width: 24)
                
                Text("服务条款")
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(Constants.Colors.textSecondary)
                    .font(.caption)
            }
        }
    }
    
    private var logoutButton: some View {
        Button {
            showLogoutConfirmation = true
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .foregroundColor(.orange)
                    .frame(width: 24)
                
                Text("退出登录")
                    .foregroundColor(.orange)
            }
        }
    }
    
    private var deleteAccountButton: some View {
        Button {
            showDeleteConfirmation = true
        } label: {
            HStack {
                Image(systemName: "trash.fill")
                    .foregroundColor(Constants.Colors.error)
                    .frame(width: 24)
                
                Text("删除账号")
                    .foregroundColor(Constants.Colors.error)
            }
        }
    }
    
    // MARK: - Helpers
    
    private var appVersionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

// MARK: - Preview

#Preview {
    SettingsView(
        user: User(
            id: "user1",
            displayName: "张三",
            phoneNumber: "+86 138 0000 0000",
            bio: "努力加班，努力生活 💼"
        ),
        onLogout: {},
        onDeleteAccount: {}
    )
}
