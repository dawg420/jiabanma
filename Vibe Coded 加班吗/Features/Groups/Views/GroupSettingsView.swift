//
//  GroupSettingsView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI

/// Settings view for a group
struct GroupSettingsView: View {
    
    @Environment(\.dismiss) private var dismiss
    let group: Group
    let isAdmin: Bool
    let onLeave: () -> Void
    let onDelete: (() -> Void)?
    let onUpdate: ((Group) -> Void)?
    
    @State private var showLeaveConfirmation = false
    @State private var showDeleteConfirmation = false
    @State private var groupName: String
    @State private var groupDescription: String
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    
    // Services
    private let groupService: GroupServiceProtocol
    private let authService: AuthServiceProtocol
    
    init(
        group: Group,
        isAdmin: Bool,
        onLeave: @escaping () -> Void,
        onDelete: (() -> Void)? = nil,
        onUpdate: ((Group) -> Void)? = nil,
        groupService: GroupServiceProtocol? = nil,
        authService: AuthServiceProtocol? = nil
    ) {
        self.group = group
        self.isAdmin = isAdmin
        self.onLeave = onLeave
        self.onDelete = onDelete
        self.onUpdate = onUpdate
        self.groupService = groupService ?? GroupService()
        self.authService = authService ?? AuthService()
        _groupName = State(initialValue: group.name)
        _groupDescription = State(initialValue: group.description ?? "")
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Edit section (admin only)
                        if isAdmin {
                            editSection
                        }
                        
                        // Info section
                        infoSection
                        
                        // Danger zone
                        dangerZoneSection
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
                .disabled(isLoading)
                
                // Loading overlay
                if isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                }
                
                // Success toast
                if let message = successMessage {
                    VStack {
                        Spacer()
                        Text(message)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Constants.Colors.success)
                            .cornerRadius(25)
                            .shadow(radius: 10)
                            .padding(.bottom, 100)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(), value: successMessage)
                }
            }
            .navigationTitle("群组设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                
                if isAdmin && hasChanges && !isLoading {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("保存") {
                            Task {
                                await saveChanges()
                            }
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .alert("离开群组", isPresented: $showLeaveConfirmation) {
                Button("取消", role: .cancel) { }
                Button("离开", role: .destructive) {
                    onLeave()
                    dismiss()
                }
            } message: {
                Text(isAdmin ? "你是管理员，离开后将自动转让给其他成员" : "确定要离开这个群组吗？")
            }
            .alert("删除群组", isPresented: $showDeleteConfirmation) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    Task {
                        await deleteGroup()
                    }
                }
            } message: {
                Text("删除后所有数据将无法恢复，确定要删除吗？")
            }
            .alert("错误", isPresented: .constant(errorMessage != nil)) {
                Button("确定", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var hasChanges: Bool {
        return groupName.trimmed != group.name || 
               groupDescription.trimmed != (group.description ?? "")
    }
    
    // MARK: - Actions
    
    /// Save group name and description changes
    private func saveChanges() async {
        // Validate name
        guard !groupName.trimmed.isEmpty else {
            errorMessage = "群组名称不能为空"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Create updated group
            var updatedGroup = group
            updatedGroup.name = groupName.trimmed
            updatedGroup.description = groupDescription.trimmed.isEmpty ? nil : groupDescription.trimmed
            
            // Update in Firebase
            try await groupService.updateGroup(updatedGroup)
            
            // Show success
            successMessage = "保存成功"
            
            // Notify parent view
            onUpdate?(updatedGroup)
            
            // Hide success message after 1.5 seconds and dismiss
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.successMessage = nil
                dismiss()
            }
            
            print("✅ Group updated successfully")
        } catch {
            errorMessage = "保存失败：\(error.localizedDescription)"
            print("❌ Error updating group: \(error)")
        }
        
        isLoading = false
    }
    
    /// Delete the group (admin only)
    private func deleteGroup() async {
        guard let userId = authService.currentUser?.id else {
            errorMessage = "用户信息错误"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await groupService.deleteGroup(id: group.id, userId: userId)
            
            print("✅ Group deleted successfully")
            
            // Notify parent and dismiss
            onDelete?()
            dismiss()
        } catch {
            errorMessage = "删除失败：\(error.localizedDescription)"
            print("❌ Error deleting group: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Sections
    
    private var editSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("基本信息")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, Constants.UI.padding)
            
            VStack(spacing: 0) {
                // Group name
                HStack {
                    Text("群组名称")
                        .font(.system(size: 16))
                    
                    Spacer()
                    
                    TextField("", text: $groupName)
                        .multilineTextAlignment(.trailing)
                        .font(.system(size: 16))
                        .foregroundColor(Constants.Colors.primary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                
                Divider()
                    .padding(.leading, 16)
                
                // Description
                VStack(alignment: .leading, spacing: 8) {
                    Text("描述")
                        .font(.system(size: 16))
                    
                    TextField("群组简介...", text: $groupDescription, axis: .vertical)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(2...4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .padding(.horizontal, Constants.UI.padding)
        }
    }
    
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("群组信息")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, Constants.UI.padding)
            
            VStack(spacing: 0) {
                InfoRow(title: "邀请码", value: group.inviteCode, isCopyable: true)
                Divider().padding(.leading, 16)
                InfoRow(title: "成员数量", value: "\(group.memberCount)")
                Divider().padding(.leading, 16)
                InfoRow(title: "打卡时间", value: "\(group.checkInStartHour):00 - 次日 03:00")
                Divider().padding(.leading, 16)
                InfoRow(title: "创建时间", value: group.createdAt.formatted(.dateTime.year().month().day()))
            }
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .padding(.horizontal, Constants.UI.padding)
        }
    }
    
    private var dangerZoneSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("危险操作")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.red)
                .padding(.horizontal, Constants.UI.padding)
            
            VStack(spacing: 0) {
                Button {
                    showLeaveConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("离开群组")
                        Spacer()
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                
                if isAdmin {
                    Divider()
                        .padding(.leading, 16)
                    
                    Button {
                        showDeleteConfirmation = true
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("删除群组")
                            Spacer()
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                }
            }
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .padding(.horizontal, Constants.UI.padding)
        }
    }
}

/// Info row component
struct InfoRow: View {
    let title: String
    let value: String
    var isCopyable: Bool = false
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
            
            Spacer()
            
            if isCopyable {
                Button {
                    UIPasteboard.general.string = value
                } label: {
                    HStack(spacing: 6) {
                        Text(value)
                            .font(.system(size: 16, weight: .semibold, design: .monospaced))
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 14))
                    }
                    .foregroundColor(Constants.Colors.primary)
                }
            } else {
                Text(value)
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    GroupSettingsView(
        group: Group(
            id: "1",
            name: "产品组",
            description: "我们是最卷的产品组",
            inviteCode: "ABC123",
            createdBy: "user1",
            createdAt: Date(),
            memberCount: 5,
            checkInStartHour: 18
        ),
        isAdmin: true,
        onLeave: {
            print("Leave group")
        },
        onDelete: {
            print("Delete group")
        },
        onUpdate: { updatedGroup in
            print("Updated group: \(updatedGroup.name)")
        }
    )
}
