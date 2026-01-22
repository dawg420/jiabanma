//
//  GroupService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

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
class GroupService: GroupServiceProtocol {
    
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
        
        // Add creator as admin member
        let member = GroupMember(
            id: UUID().uuidString,
            userId: createdBy,
            groupId: group.id,
            joinedAt: Date(),
            role: GroupMember.MemberRole.admin,
            totalCheckIns: 0,
            currentStreak: 0,
            longestStreak: 0,
            currentAntiStreak: 0,
            lastCheckInDate: nil
        )
        
        try await groupRepository.addMember(member, to: group.id)
        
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
        if let _ = try await groupRepository.getMember(userId: userId, in: group.id) {
            throw NSError(
                domain: "GroupService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "你已经是该群组成员"]
            )
        }
        
        // Add as regular member
        let member = GroupMember(
            id: UUID().uuidString,
            userId: userId,
            groupId: group.id,
            joinedAt: Date(),
            role: GroupMember.MemberRole.member,
            totalCheckIns: 0,
            currentStreak: 0,
            longestStreak: 0,
            currentAntiStreak: 0,
            lastCheckInDate: nil
        )
        
        try await groupRepository.addMember(member, to: group.id)
        
        print("✅ User \(userId) joined group: \(group.name)")
        return group
    }
    
    func leaveGroup(groupId: String, userId: String) async throws {
        // Check if user is admin
        guard let member = try await groupRepository.getMember(userId: userId, in: groupId) else {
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
        if member.role == GroupMember.MemberRole.admin && group.memberCount <= 1 {
            try await deleteGroup(id: groupId, userId: userId)
            return
        }
        
        // If admin and not last member, transfer ownership
        if member.role == GroupMember.MemberRole.admin {
            // Get all members
            let members = try await groupRepository.getGroupMembers(groupId: groupId)
            // Find first non-admin member
            if let newAdmin = members.first(where: { $0.userId != userId }) {
                var updatedAdmin = newAdmin
                updatedAdmin.role = GroupMember.MemberRole.admin
                try await groupRepository.updateMember(updatedAdmin, in: groupId)
            }
        }
        
        // Remove member
        try await groupRepository.removeMember(userId: userId, from: groupId)
        
        print("✅ User \(userId) left group: \(group.name)")
    }
    
    func updateGroup(_ group: Group) async throws {
        try await groupRepository.updateGroup(group)
    }
    
    func deleteGroup(id: String, userId: String) async throws {
        // Check if user is admin
        guard let member = try await groupRepository.getMember(userId: userId, in: id),
              member.role == GroupMember.MemberRole.admin else {
            throw NSError(
                domain: "GroupService",
                code: 403,
                userInfo: [NSLocalizedDescriptionKey: "只有管理员可以删除群组"]
            )
        }
        
        try await groupRepository.deleteGroup(id: id)
        print("✅ Group deleted: \(id)")
    }
    
    func getUserGroups(userId: String) async throws -> [Group] {
        return try await groupRepository.getUserGroups(userId: userId)
    }
    
    func getGroupMembers(groupId: String) async throws -> [GroupMember] {
        let members = try await groupRepository.getGroupMembers(groupId: groupId)
        
        // Fetch user info for each member
        var membersWithUsers: [GroupMember] = []
        for var member in members {
            if let user = try await userRepository.getUser(id: member.userId) {
                member.user = user
            }
            membersWithUsers.append(member)
        }
        
        return membersWithUsers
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
}
