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
    
    @State private var showLeaveConfirmation = false
    @State private var showDeleteConfirmation = false
    @State private var groupName: String
    @State private var groupDescription: String
    
    init(group: Group, isAdmin: Bool, onLeave: @escaping () -> Void) {
        self.group = group
        self.isAdmin = isAdmin
        self.onLeave = onLeave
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
            }
            .navigationTitle("群组设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                
                if isAdmin && (groupName != group.name || groupDescription != (group.description ?? "")) {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("保存") {
                            // TODO: Save changes in Phase 2.4
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .alert("离开群组", isPresented: $showLeaveConfirmation) {
                Button("取消", role: .cancel) { }
                Button("离开", role: .destructive) {
                    onLeave()
                }
            } message: {
                Text(isAdmin ? "你是管理员，离开后将自动转让给其他成员" : "确定要离开这个群组吗？")
            }
            .alert("删除群组", isPresented: $showDeleteConfirmation) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    // TODO: Delete group in Phase 2.4
                }
            } message: {
                Text("删除后所有数据将无法恢复，确定要删除吗？")
            }
        }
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
        }
    )
}
