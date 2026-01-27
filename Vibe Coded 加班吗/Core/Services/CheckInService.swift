//
//  CheckInService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system + User stats aggregation
//

import Foundation
import FirebaseFirestore

/// Protocol for check-in business logic
protocol CheckInServiceProtocol {
    /// Perform a check-in (push to stack)
    func performCheckIn(userId: String, groupId: String) async throws -> CheckIn
    
    /// Undo a check-in (pop from stack)
    func undoCheckIn(userId: String, groupId: String, checkIn: CheckIn) async throws
    
    /// Get today's check-in if exists
    func getTodayCheckIn(userId: String, groupId: String) async throws -> CheckIn?
    
    /// Get list of members who checked in today with their check-in data
    func getTodayWarriors(groupId: String) async throws -> [(member: GroupMember, checkIn: CheckIn)]
    
    /// Check if check-in is allowed at current time
    func canCheckIn() -> (canCheckIn: Bool, reason: String?)
    
    /// Check if a check-in can be undone (within time limit)
    func canUndo(checkIn: CheckIn) -> Bool
}

/// Service for handling check-in operations
/// Uses stack-based approach - no stored streaks
class CheckInService: CheckInServiceProtocol {
    
    private let checkInRepository: CheckInRepositoryProtocol
    private let groupRepository: GroupRepositoryProtocol
    private let userStatsService: UserStatsServiceProtocol
    
    init(
        checkInRepository: CheckInRepositoryProtocol,
        groupRepository: GroupRepositoryProtocol,
        userStatsService: UserStatsServiceProtocol? = nil
    ) {
        self.checkInRepository = checkInRepository
        self.groupRepository = groupRepository
        self.userStatsService = userStatsService ?? UserStatsService()
    }
    
    /// Perform a check-in (push to stack)
    func performCheckIn(userId: String, groupId: String) async throws -> CheckIn {
        // Validate check-in time window
        let validation = canCheckIn()
        guard validation.canCheckIn else {
            throw CheckInError.outsideTimeWindow(reason: validation.reason ?? "不在打卡时间内")
        }
        
        // Check if already checked in today
        if let existingCheckIn = try await checkInRepository.getTodayCheckIn(userId: userId, groupId: groupId) {
            throw CheckInError.alreadyCheckedIn
        }
        
        // Push check-in to stack
        let checkIn = try await checkInRepository.pushCheckIn(userId: userId, groupId: groupId)
        
        print("✅ Check-in successful for user \(userId) in group \(groupId)")
        
        // Refresh user's aggregated stats
        try await userStatsService.refreshUserStats(userId: userId)
        
        return checkIn
    }
    
    /// Undo a check-in (pop from stack)
    func undoCheckIn(userId: String, groupId: String, checkIn: CheckIn) async throws {
        // Validate undo is allowed
        guard canUndo(checkIn: checkIn) else {
            throw CheckInError.undoTimeExpired
        }
        
        // Pop check-in from stack
        try await checkInRepository.popCheckIn(userId: userId, groupId: groupId, date: checkIn.date)
        
        print("✅ Check-in undone for user \(userId) in group \(groupId)")
        
        // Refresh user's aggregated stats
        try await userStatsService.refreshUserStats(userId: userId)
    }
    
    /// Get today's check-in for a user
    func getTodayCheckIn(userId: String, groupId: String) async throws -> CheckIn? {
        return try await checkInRepository.getTodayCheckIn(userId: userId, groupId: groupId)
    }
    
    /// Get list of members who checked in today
    func getTodayWarriors(groupId: String) async throws -> [(member: GroupMember, checkIn: CheckIn)] {
        print("📅 Getting warriors for group: \(groupId)")
        
        // Get all members who checked in today
        let todayCheckIns = try await checkInRepository.getTodayCheckIns(groupId: groupId)
        
        print("📝 Found \(todayCheckIns.count) check-ins for today")
        
        // Get member info for each check-in
        var warriors: [(member: GroupMember, checkIn: CheckIn)] = []
        
        for (userId, checkIn) in todayCheckIns {
            if var member = try? await groupRepository.getMember(userId: userId, in: groupId, loadCheckIns: true) {
                // Load user info
                let userRepo = FirebaseUserRepository()
                if let user = try? await userRepo.getUser(id: userId) {
                    member.user = user
                }
                
                warriors.append((member: member, checkIn: checkIn))
                print("✅ Added warrior: \(member.user?.displayName ?? userId)")
            } else {
                print("⚠️ Could not find member for userId: \(userId)")
            }
        }
        
        // Sort by check-in time (earliest first)
        warriors.sort { $0.checkIn.checkedInAt < $1.checkIn.checkedInAt }
        
        print("🎖️ Returning \(warriors.count) warriors")
        return warriors
    }
    
    /// Check if check-in is allowed at current time
    func canCheckIn() -> (canCheckIn: Bool, reason: String?) {
        if DateUtils.isWithinCheckInWindow() {
            return (true, nil)
        } else {
            let startHour = Constants.CheckIn.startHour
            let endHour = Constants.CheckIn.endHour
            return (false, "打卡时间为 \(startHour):00 - 次日 0\(endHour):00")
        }
    }
    
    /// Check if check-in can be undone (within 30 minutes)
    func canUndo(checkIn: CheckIn) -> Bool {
        return DateUtils.canUndo(checkInTime: checkIn.checkedInAt)
    }
}

// MARK: - Check-In Errors

enum CheckInError: LocalizedError {
    case outsideTimeWindow(reason: String)
    case alreadyCheckedIn
    case undoTimeExpired
    case checkInFailed
    
    var errorDescription: String? {
        switch self {
        case .outsideTimeWindow(let reason):
            return reason
        case .alreadyCheckedIn:
            return "今天已经打过卡了"
        case .undoTimeExpired:
            return "撤销时间已过（限30分钟内）"
        case .checkInFailed:
            return "打卡失败，请重试"
        }
    }
}
