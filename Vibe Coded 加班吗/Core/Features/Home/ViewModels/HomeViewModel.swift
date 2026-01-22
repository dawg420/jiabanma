//
//  HomeViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import Combine

/// ViewModel for home screen (group list)
@MainActor
class HomeViewModel: ObservableObject {
    
    @Published var groups: [Group] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showCreateGroup: Bool = false
    @Published var showJoinGroup: Bool = false
    @Published var showDiagnostics: Bool = false
    
    private let groupService: GroupServiceProtocol
    private let authService: AuthServiceProtocol
    
    init(
        groupService: GroupServiceProtocol,
        authService: AuthServiceProtocol
    ) {
        self.groupService = groupService
        self.authService = authService
    }
    
    var currentUserId: String? {
        return authService.currentUser?.id
    }
    
    var hasGroups: Bool {
        return !groups.isEmpty
    }
    
    // MARK: - Actions
    
    func loadGroups() async {
        guard let userId = currentUserId else {
            errorMessage = "用户未登录"
            print("❌ No current user ID")
            return
        }
        
        print("🔍 Loading groups for user: \(userId)")
        isLoading = true
        errorMessage = nil
        
        do {
            groups = try await groupService.getUserGroups(userId: userId)
            print("✅ Loaded \(groups.count) groups")
            if groups.isEmpty {
                print("⚠️ User has no groups yet")
            } else {
                for group in groups {
                    print("   - \(group.name) (ID: \(group.id))")
                }
            }
        } catch {
            errorMessage = "加载群组失败: \(error.localizedDescription)"
            print("❌ Error loading groups: \(error)")
            print("   Error details: \(error)")
        }
        
        isLoading = false
    }
    
    func refreshGroups() async {
        await loadGroups()
    }
    
    func showCreateGroupSheet() {
        showCreateGroup = true
    }
    
    func showJoinGroupSheet() {
        showJoinGroup = true
    }
}
