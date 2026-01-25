//
//  LeaderboardService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//  Updated: Stack-based check-in system - uses computed stats
//

import Foundation

/// Protocol for leaderboard service operations
protocol LeaderboardServiceProtocol {
    func getLeaderboard(groupId: String, type: LeaderboardType) async throws -> [RankedMember]
    func getMemberRank(groupId: String, userId: String, type: LeaderboardType) async throws -> Int?
}

/// Type of leaderboard
enum LeaderboardType {
    case total      // Total check-ins
    case streak     // Current streak
    case antiStreak // Current anti-streak (days without check-in)
    
    var title: String {
        switch self {
        case .total:
            return "总加班天数"
        case .streak:
            return "连续加班"
        case .antiStreak:
            return "摸鱼天数"
        }
    }
    
    var emptyMessage: String {
        switch self {
        case .total:
            return "还没有人加班过"
        case .streak:
            return "还没有连续加班记录"
        case .antiStreak:
            return "大家都在努力加班！"
        }
    }
}

/// Ranked member for leaderboard display
struct RankedMember: Identifiable {
    let id: String
    let member: GroupMember
    let rank: Int
    let score: Int
    
    var medal: String? {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return nil
        }
    }
    
    var rankText: String {
        if let medal = medal {
            return medal
        }
        return "#\(rank)"
    }
}

/// Implementation of leaderboard service
/// Uses computed stats from member's check-in stack
class LeaderboardService: LeaderboardServiceProtocol {
    
    private let groupRepository: GroupRepositoryProtocol
    
    init(groupRepository: GroupRepositoryProtocol = FirebaseGroupRepository()) {
        self.groupRepository = groupRepository
    }
    
    // MARK: - Leaderboard Operations
    
    func getLeaderboard(groupId: String, type: LeaderboardType) async throws -> [RankedMember] {
        // Fetch all members with their check-in stacks
        var members = try await groupRepository.getGroupMembers(groupId: groupId, loadCheckIns: true)
        
        // Load user data for each member
        let userRepo = FirebaseUserRepository()
        for i in 0..<members.count {
            if members[i].user == nil {
                if let user = try? await userRepo.getUser(id: members[i].userId) {
                    members[i].user = user
                }
            }
        }
        
        // Sort based on leaderboard type (stats are computed from check-in stack)
        members = sortMembers(members, by: type)
        
        // Assign ranks
        let rankedMembers = assignRanks(to: members, type: type)
        
        return rankedMembers
    }
    
    func getMemberRank(groupId: String, userId: String, type: LeaderboardType) async throws -> Int? {
        let leaderboard = try await getLeaderboard(groupId: groupId, type: type)
        return leaderboard.first(where: { $0.member.userId == userId })?.rank
    }
    
    // MARK: - Private Helpers
    
    private func sortMembers(_ members: [GroupMember], by type: LeaderboardType) -> [GroupMember] {
        switch type {
        case .total:
            // Sort by total check-ins (descending)
            return members.sorted { $0.totalCheckIns > $1.totalCheckIns }
            
        case .streak:
            // Sort by current streak (descending)
            return members.sorted { member1, member2 in
                if member1.currentStreak != member2.currentStreak {
                    return member1.currentStreak > member2.currentStreak
                }
                // If streaks are equal, sort by total check-ins as tiebreaker
                return member1.totalCheckIns > member2.totalCheckIns
            }
            
        case .antiStreak:
            // Sort by current anti-streak (descending) - who's been slacking the most
            return members.sorted { member1, member2 in
                if member1.currentAntiStreak != member2.currentAntiStreak {
                    return member1.currentAntiStreak > member2.currentAntiStreak
                }
                // If anti-streaks are equal, sort by fewest total check-ins
                return member1.totalCheckIns < member2.totalCheckIns
            }
        }
    }
    
    private func assignRanks(to members: [GroupMember], type: LeaderboardType) -> [RankedMember] {
        var rankedMembers: [RankedMember] = []
        var currentRank = 1
        var previousScore: Int?
        
        for (index, member) in members.enumerated() {
            let score = getScore(for: member, type: type)
            
            // Skip members with zero score (except for anti-streak)
            if score == 0 && type != .antiStreak {
                continue
            }
            
            // Handle tied scores - members with same score get same rank
            if let prevScore = previousScore, score == prevScore {
                // Keep the same rank as previous
            } else {
                currentRank = rankedMembers.count + 1
            }
            
            let rankedMember = RankedMember(
                id: member.id,
                member: member,
                rank: currentRank,
                score: score
            )
            
            rankedMembers.append(rankedMember)
            previousScore = score
        }
        
        return rankedMembers
    }
    
    private func getScore(for member: GroupMember, type: LeaderboardType) -> Int {
        switch type {
        case .total:
            return member.totalCheckIns
        case .streak:
            return member.currentStreak
        case .antiStreak:
            return member.currentAntiStreak
        }
    }
}
