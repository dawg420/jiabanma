//
//  GroupManagementViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import Combine

/// ViewModel for creating and joining groups
@MainActor
class GroupManagementViewModel: ObservableObject {
    
    // Create Group
    @Published var groupName: String = ""
    @Published var groupDescription: String = ""
    @Published var checkInStartHour: Int = 18
    
    // Join Group
    @Published var inviteCode: String = ""
    
    // State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var createdGroup: Group?
    @Published var joinedGroup: Group?
    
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
    
    var canCreateGroup: Bool {
        return !groupName.trimmed.isEmpty && !isLoading
    }
    
    var canJoinGroup: Bool {
        return inviteCode.count == 6 && !isLoading
    }
    
    // MARK: - Create Group
    
    func createGroup() async {
        guard canCreateGroup, let userId = currentUserId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let group = try await groupService.createGroup(
                name: groupName,
                description: groupDescription.isEmpty ? nil : groupDescription,
                createdBy: userId,
                checkInStartHour: checkInStartHour
            )
            
            createdGroup = group
            print("✅ Group created successfully: \(group.name)")
            
            // Reset form
            groupName = ""
            groupDescription = ""
            checkInStartHour = 18
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error creating group: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Join Group
    
    func joinGroup() async {
        guard canJoinGroup, let userId = currentUserId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let group = try await groupService.joinGroup(
                inviteCode: inviteCode,
                userId: userId
            )
            
            joinedGroup = group
            print("✅ Joined group successfully: \(group.name)")
            
            // Reset form
            inviteCode = ""
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error joining group: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Helper Methods
    
    func clearError() {
        errorMessage = nil
    }
    
    func reset() {
        groupName = ""
        groupDescription = ""
        checkInStartHour = 18
        inviteCode = ""
        errorMessage = nil
        createdGroup = nil
        joinedGroup = nil
    }
}
