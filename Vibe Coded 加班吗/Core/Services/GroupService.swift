//
//  GroupService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system + User groupIds management
//

import Foundation

/// Protocol for handling user cleanup before account deletion
protocol UserCleanupServiceProtocol {
    func cleanupUserData(userId: String) async throws
}

/// Protocol for group service operations
protocol GroupServiceProtocol {
    func createGroup(name: String, description: String?, createdBy: String, checkInStartHour: Int) async throws -> Group
    func joinGroup(inviteCode: String, userId: String) async throws -> Group
    func leaveGroup(groupId: String, userId: String) async throws
    func updateGroup(_ group: Group) async throws
    func deleteGroup(id: String, userId: String) async throws
    func getUserGroups(userId: String) async throws -> [Group]
    func getGroupMembers(groupId: String) async throws -> [GroupMember]
}

/// Implementation of group service
class GroupService: GroupServiceProtocol, UserCleanupServiceProtocol {
    
    private let groupRepository: GroupRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    
    init(
        groupRepository: GroupRepositoryProtocol = FirebaseGroupRepository(),
        userRepository: UserRepositoryProtocol = FirebaseUserRepository()
    ) {
        self.groupRepository = groupRepository
        self.userRepository = userRepository
    }
    
    // MARK: - Group Operations
    
    func createGroup(
        name: String,
        description: String?,
        createdBy: String,
        checkInStartHour: Int = 18
    ) async throws -> Group {
        // Validate group name
        guard !name.trimmed.isEmpty else {
            throw NSError(
                domain: "GroupService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "群组名称不能为空"]
            )
        }
        
        // Generate unique invite code
        let inviteCode = generateInviteCode()
        
        // Create group
        let group = Group(
            id: UUID().uuidString,
            name: name.trimmed,
            description: description?.trimmed,
            inviteCode: inviteCode,
            createdBy: createdBy,
            createdAt: Date(),
            memberCount: 0,  // Will be incremented when creator is added as member
            checkInStartHour: checkInStartHour
        )
        
        try await groupRepository.createGroup(group)
        
        // Add creator as admin member (minimal data - no stored stats)
        let member = GroupMember(
            id: createdBy,
            userId: createdBy,
            groupId: group.id,
            joinedAt: Date(),
            role: .admin
        )
        
        try await groupRepository.addMember(member, to: group.id)
        
        // Add group to user's groupIds array
        try await userRepository.addGroupToUser(userId: createdBy, groupId: group.id)
        
        print("✅ Group created: \(group.name) with invite code: \(inviteCode)")
        return group
    }
    
    func joinGroup(inviteCode: String, userId: String) async throws -> Group {
        // Find group by invite code
        guard let group = try await groupRepository.getGroupByInviteCode(inviteCode.uppercased()) else {
            throw NSError(
                domain: "GroupService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "邀请码无效"]
            )
        }
        
        // Check if already a member
        if let _ = try await groupRepository.getMember(userId: userId, in: group.id, loadCheckIns: false) {
            throw NSError(
                domain: "GroupService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "你已经是该群组成员"]
            )
        }
        
        // Add as regular member (minimal data - no stored stats)
        let member = GroupMember(
            id: userId,
            userId: userId,
            groupId: group.id,
            joinedAt: Date(),
            role: .member
        )
        
        try await groupRepository.addMember(member, to: group.id)
        
        // Add group to user's groupIds array
        try await userRepository.addGroupToUser(userId: userId, groupId: group.id)
        
        print("✅ User \(userId) joined group: \(group.name)")
        return group
    }
    
    func leaveGroup(groupId: String, userId: String) async throws {
        // Check if user is a member
        guard let member = try await groupRepository.getMember(userId: userId, in: groupId, loadCheckIns: false) else {
            throw NSError(
                domain: "GroupService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "你不是该群组成员"]
            )
        }
        
        // Get group
        guard let group = try await groupRepository.getGroup(id: groupId) else {
            throw NSError(
                domain: "GroupService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "群组不存在"]
            )
        }
        
        // If admin and only member, delete group
        if member.role == .admin && group.memberCount <= 1 {
            try await deleteGroup(id: groupId, userId: userId)
            return
        }
        
        // If admin and not last member, transfer ownership
        if member.role == .admin {
            // Get all members (without loading check-ins for efficiency)
            let members = try await groupRepository.getGroupMembers(groupId: groupId, loadCheckIns: false)
            // Find first non-admin member
            if var newAdmin = members.first(where: { $0.userId != userId }) {
                newAdmin.role = .admin
                // Update the new admin (just need to update role)
                try await groupRepository.addMember(newAdmin, to: groupId)
            }
        }
        
        // Remove member (this also deletes their check-ins subcollection)
        try await groupRepository.removeMember(userId: userId, from: groupId)
        
        // Remove group from user's groupIds array
        try await userRepository.removeGroupFromUser(userId: userId, groupId: groupId)
        
        // Refresh user stats since they left a group
        let userStatsService = UserStatsService()
        try await userStatsService.refreshUserStats(userId: userId)
        
        print("✅ User \(userId) left group: \(group.name)")
    }
    
    func updateGroup(_ group: Group) async throws {
        try await groupRepository.updateGroup(group)
    }
    
    func deleteGroup(id: String, userId: String) async throws {
        // Check if user is admin
        guard let member = try await groupRepository.getMember(userId: userId, in: id, loadCheckIns: false),
              member.role == .admin else {
            throw NSError(
                domain: "GroupService",
                code: 403,
                userInfo: [NSLocalizedDescriptionKey: "只有管理员可以删除群组"]
            )
        }
        
        // Get all members to update their groupIds
        let members = try await groupRepository.getGroupMembers(groupId: id, loadCheckIns: false)
        
        // Remove group from all members' groupIds arrays
        for member in members {
            try await userRepository.removeGroupFromUser(userId: member.userId, groupId: id)
        }
        
        try await groupRepository.deleteGroup(id: id)
        
        // Refresh stats for all affected users
        let userStatsService = UserStatsService()
        for member in members {
            try await userStatsService.refreshUserStats(userId: member.userId)
        }
        
        print("✅ Group deleted: \(id)")
    }
    
    func getUserGroups(userId: String) async throws -> [Group] {
        return try await groupRepository.getUserGroups(userId: userId)
    }
    
    func getGroupMembers(groupId: String) async throws -> [GroupMember] {
        var members = try await groupRepository.getGroupMembers(groupId: groupId, loadCheckIns: true)
        
        // Fetch user info for each member
        for i in 0..<members.count {
            if let user = try await userRepository.getUser(id: members[i].userId) {
                members[i].user = user
            }
        }
        
        return members
    }
    
    // MARK: - Helper Methods
    
    /// Generate 6-character alphanumeric invite code (no ambiguous characters)
    private func generateInviteCode() -> String {
        // Characters excluding: 0, O, I, 1, L (ambiguous)
        let characters = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"
        var code = ""
        
        for _ in 0..<6 {
            if let randomChar = characters.randomElement() {
                code.append(randomChar)
            }
        }
        
        return code
    }
    
    // MARK: - UserCleanupServiceProtocol
    
    /// Cleanup user data before account deletion (leave all groups)
    func cleanupUserData(userId: String) async throws {
        print("🧹 Cleaning up user data for: \(userId)")
        
        // Get all groups the user belongs to
        let userGroups = try await getUserGroups(userId: userId)
        print("📋 Found \(userGroups.count) groups to leave")
        
        // Leave each group
        for group in userGroups {
            do {
                print("👋 Leaving group: \(group.name) (\(group.id))")
                try await leaveGroup(groupId: group.id, userId: userId)
                print("✅ Left group: \(group.name)")
            } catch {
                // Log but don't fail - continue cleaning up other groups
                print("⚠️ Error leaving group \(group.name): \(error.localizedDescription)")
            }
        }
        
        print("✅ User cleanup completed for: \(userId)")
    }
}
