//
//  UserStatsService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 25/1/26.
//
//  Service for aggregating user stats across all groups.
//  Stats are the MAXIMUM values across all groups the user belongs to.
//

import Foundation

/// Protocol for user stats aggregation service
protocol UserStatsServiceProtocol {
    /// Recalculate and update user's aggregated stats from all groups
    func refreshUserStats(userId: String) async throws
}

/// Service for aggregating user statistics across all groups
class UserStatsService: UserStatsServiceProtocol {
    
    private let userRepository: UserRepositoryProtocol
    private let groupRepository: GroupRepositoryProtocol
    
    init(
        userRepository: UserRepositoryProtocol = FirebaseUserRepository(),
        groupRepository: GroupRepositoryProtocol = FirebaseGroupRepository()
    ) {
        self.userRepository = userRepository
        self.groupRepository = groupRepository
    }
    
    /// Recalculate and update user's aggregated stats from all groups
    /// This should be called after any check-in or undo operation
    func refreshUserStats(userId: String) async throws {
        print("🔄 [UserStatsService] Refreshing stats for user: \(userId)")
        
        // Get user to find their groups
        guard let user = try await userRepository.getUser(id: userId) else {
            print("❌ [UserStatsService] User not found: \(userId)")
            return
        }
        
        let groupIds = user.groupIds
        
        if groupIds.isEmpty {
            // No groups, reset stats to 0
            try await userRepository.updateUserStats(
                userId: userId,
                totalCheckIns: 0,
                currentStreak: 0,
                longestStreak: 0
            )
            print("✅ [UserStatsService] User has no groups, stats reset to 0")
            return
        }
        
        // Aggregate stats from all groups
        var maxTotalCheckIns = 0
        var maxCurrentStreak = 0
        var maxLongestStreak = 0
        
        for groupId in groupIds {
            // Get member data with check-ins loaded
            if let member = try await groupRepository.getMember(
                userId: userId,
                in: groupId,
                loadCheckIns: true
            ) {
                // Stats are computed properties from check-in stack
                maxTotalCheckIns = max(maxTotalCheckIns, member.totalCheckIns)
                maxCurrentStreak = max(maxCurrentStreak, member.currentStreak)
                maxLongestStreak = max(maxLongestStreak, member.longestStreak)
                
                print("📊 [UserStatsService] Group \(groupId): total=\(member.totalCheckIns), streak=\(member.currentStreak), longest=\(member.longestStreak)")
            }
        }
        
        // Update user document with max stats
        try await userRepository.updateUserStats(
            userId: userId,
            totalCheckIns: maxTotalCheckIns,
            currentStreak: maxCurrentStreak,
            longestStreak: maxLongestStreak
        )
        
        print("✅ [UserStatsService] Updated user stats: total=\(maxTotalCheckIns), streak=\(maxCurrentStreak), longest=\(maxLongestStreak)")
    }
}
