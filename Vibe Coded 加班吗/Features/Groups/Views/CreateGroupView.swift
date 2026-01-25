//
//  CreateGroupView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import Combine

/// View for creating a new group
struct CreateGroupView: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: GroupManagementViewModel
    @State private var showInviteCode: Bool = false
    
    let onGroupCreated: () -> Void
    
    init(authService: AuthService, onGroupCreated: @escaping () -> Void) {
        let groupService = GroupService(
            groupRepository: FirebaseGroupRepository(),
            userRepository: FirebaseUserRepository()
        )
        _viewModel = StateObject(
            wrappedValue: GroupManagementViewModel(
                groupService: groupService,
                authService: authService
            )
        )
        self.onGroupCreated = onGroupCreated
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("💼")
                                .font(.system(size: 60))
                            
                            Text("创建群组")
                                .font(.system(size: 24, weight: .bold))
                            
                            Text("邀请你的同事一起记录加班时光")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 16) {
                            // Group name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("群组名称")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                TextField("", text: $viewModel.groupName)
                                    .placeholder(when: viewModel.groupName.isEmpty) {
                                        Text("例如：产品组")
                                            .foregroundColor(.gray)
                                    }
                                    .font(.system(size: 16))
                                    .padding()
                                    .background(Constants.Colors.cardBackground)
                                    .cornerRadius(Constants.UI.cornerRadius)
                            }
                            
                            // Description (optional)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("描述（可选）")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                TextField("", text: $viewModel.groupDescription, axis: .vertical)
                                    .placeholder(when: viewModel.groupDescription.isEmpty) {
                                        Text("群组简介...")
                                            .foregroundColor(.gray)
                                    }
                                    .font(.system(size: 16))
                                    .lineLimit(3...6)
                                    .padding()
                                    .background(Constants.Colors.cardBackground)
                                    .cornerRadius(Constants.UI.cornerRadius)
                            }
                            
                            // Check-in start hour
                            VStack(alignment: .leading, spacing: 8) {
                                Text("打卡开始时间")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                Picker("开始时间", selection: $viewModel.checkInStartHour) {
                                    ForEach(17...23, id: \.self) { hour in
                                        Text("\(hour):00").tag(hour)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                        .padding(.horizontal, Constants.UI.padding)
                        
                        // Create button
                        Button {
                            Task {
                                await viewModel.createGroup()
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: "plus.circle.fill")
                                    Text("创建群组")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: Constants.UI.buttonHeight)
                            .background(viewModel.canCreateGroup ? Constants.Colors.primary : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(Constants.UI.cornerRadius)
                        }
                        .disabled(!viewModel.canCreateGroup)
                        .padding(.horizontal, Constants.UI.padding)
                        
                        // Error message
                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                                .padding(.horizontal, Constants.UI.padding)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .dismissKeyboardInteractively()
            .simultaneousGesture(
                TapGesture().onEnded {
                    hideKeyboard()
                }
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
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
            .onChange(of: viewModel.createdGroup) { oldValue, newValue in
                if newValue != nil {
                    showInviteCode = true
                }
            }
            .sheet(isPresented: $showInviteCode) {
                if let group = viewModel.createdGroup {
                    InviteCodeView(group: group) {
                        onGroupCreated()
                        dismiss()
                    }
                }
            }
        }
    }
}

/// View showing invite code after group creation
struct InviteCodeView: View {
    
    @Environment(\.dismiss) private var dismiss
    let group: Group
    let onDone: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Success icon
            ZStack {
                Circle()
                    .fill(Constants.Colors.primary.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Constants.Colors.primary)
            }
            
            // Title
            VStack(spacing: 8) {
                Text("群组创建成功！")
                    .font(.system(size: 24, weight: .bold))
                
                Text("分享邀请码给你的同事")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
            }
            
            // Invite code
            VStack(spacing: 12) {
                Text("邀请码")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                
                Text(group.inviteCode)
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(Constants.Colors.primary)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(Constants.Colors.primary.opacity(0.1))
                    .cornerRadius(16)
                
                Button {
                    UIPasteboard.general.string = group.inviteCode
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.on.doc")
                        Text("复制邀请码")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Constants.Colors.primary)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            // Done button
            Button {
                onDone()
            } label: {
                Text("完成")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: Constants.UI.buttonHeight)
                    .background(Constants.Colors.primary)
                    .foregroundColor(.white)
                    .cornerRadius(Constants.UI.cornerRadius)
            }
            .padding(.horizontal, Constants.UI.padding)
            .padding(.bottom, 32)
        }
        .background(Constants.Colors.backgroundLight)
        .interactiveDismissDisabled()
    }
}

#Preview {
    CreateGroupView(authService: AuthService()) {
        print("Group created")
    }
}
