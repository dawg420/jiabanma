//
//  JoinGroupView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import Combine

/// View for joining a group via invite code
struct JoinGroupView: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: GroupManagementViewModel
    @FocusState private var isCodeFocused: Bool
    
    let onGroupJoined: () -> Void
    
    init(authService: AuthService, onGroupJoined: @escaping () -> Void) {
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
        self.onGroupJoined = onGroupJoined
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    Spacer()
                    
                    // Header
                    VStack(spacing: 12) {
                        Text("🎯")
                            .font(.system(size: 60))
                        
                        Text("加入群组")
                            .font(.system(size: 24, weight: .bold))
                        
                        Text("输入6位邀请码")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    
                    // Invite code input
                    VStack(spacing: 16) {
                        InviteCodeTextField(code: $viewModel.inviteCode)
                            .focused($isCodeFocused)
                        
                        Text("不区分大小写")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 32)
                    
                    // Join button
                    Button {
                        Task {
                            await viewModel.joinGroup()
                        }
                    } label: {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "person.badge.plus")
                                Text("加入群组")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.UI.buttonHeight)
                        .background(viewModel.canJoinGroup ? Constants.Colors.primary : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(Constants.UI.cornerRadius)
                    }
                    .disabled(!viewModel.canJoinGroup)
                    .padding(.horizontal, Constants.UI.padding)
                    
                    // Error message
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                            .padding(.horizontal, Constants.UI.padding)
                    }
                    
                    Spacer()
                    Spacer()
                }
            }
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
            .simultaneousGesture(
                TapGesture().onEnded {
                    hideKeyboard()
                }
            )
            .onAppear {
                isCodeFocused = true
            }
            .onChange(of: viewModel.joinedGroup) { oldValue, newValue in
                if newValue != nil {
                    onGroupJoined()
                    dismiss()
                }
            }
        }
    }
}

/// Custom text field for 6-character invite code
struct InviteCodeTextField: View {
    
    @Binding var code: String
    @FocusState private var internalFocus: Bool
    
    private var externalFocus: FocusState<Bool>.Binding?
    
    init(code: Binding<String>, isFocused: FocusState<Bool>.Binding) {
        self._code = code
        self.externalFocus = isFocused
    }
    
    init(code: Binding<String>) {
        self._code = code
        self.externalFocus = nil
    }
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<6, id: \.self) { index in
                CodeBox(character: characterAt(index: index))
            }
        }
        .background(
            TextField("", text: $code)
                .keyboardType(.asciiCapable)
                .textInputAutocapitalization(.characters)
                .focused(externalFocus ?? $internalFocus)
                .onChange(of: code) { oldValue, newValue in
                    // Limit to 6 characters, uppercase only
                    let cleaned = newValue.uppercased().filter { $0.isLetter || $0.isNumber }
                    if cleaned.count > 6 {
                        code = String(cleaned.prefix(6))
                    } else {
                        code = cleaned
                    }
                }
                .opacity(0)
        )
    }
    
    private func characterAt(index: Int) -> String? {
        guard index < code.count else { return nil }
        let stringIndex = code.index(code.startIndex, offsetBy: index)
        return String(code[stringIndex])
    }
}

/// Single box for invite code character
struct CodeBox: View {
    let character: String?
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .stroke(character != nil ? Constants.Colors.primary : Color.gray.opacity(0.3), lineWidth: 2)
                .frame(width: 48, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Constants.Colors.cardBackground)
                )
            
            if let character = character {
                Text(character)
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(Constants.Colors.primary)
            }
        }
    }
}

#Preview {
    JoinGroupView(authService: AuthService()) {
        print("Group joined")
    }
}
