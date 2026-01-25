//
//  CheckInService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import FirebaseFirestore

/// Protocol for check-in business logic
protocol CheckInServiceProtocol {
    func performCheckIn(userId: String, groupId: String) async throws -> CheckIn
    func undoCheckIn(userId: String, groupId: String, checkIn: CheckIn) async throws
    func getTodayCheckIn(userId: String, groupId: String) async throws -> CheckIn?
    func getTodayWarriors(groupId: String) async throws -> [(member: GroupMember, checkIn: CheckIn)]
    func canCheckIn() -> (canCheckIn: Bool, reason: String?)
    func canUndo(checkIn: CheckIn) -> Bool
}

/// Service for handling check-in operations
class CheckInService: CheckInServiceProtocol {
    
    private let checkInRepository: CheckInRepositoryProtocol
    private let groupRepository: GroupRepositoryProtocol
    
    init(
        checkInRepository: CheckInRepositoryProtocol,
        groupRepository: GroupRepositoryProtocol
    ) {
        self.checkInRepository = checkInRepository
        self.groupRepository = groupRepository
    }
    
    /// Perform a check-in
    func performCheckIn(userId: String, groupId: String) async throws -> CheckIn {
        // Validate check-in time window
        let validation = canCheckIn()
        guard validation.canCheckIn else {
            throw CheckInError.outsideTimeWindow(reason: validation.reason ?? "不在打卡时间内")
        }
        
        // Get the appropriate date string for check-in
        let dateString = DateUtils.checkInDateString()
        
        // Check if already checked in today
        if let existingCheckIn = try await checkInRepository.getCheckIn(
            userId: userId,
            groupId: groupId,
            date: dateString
        ), existingCheckIn.isActive {
            throw CheckInError.alreadyCheckedIn
        }
        
        // Create check-in
        try await checkInRepository.createCheckIn(
            userId: userId,
            groupId: groupId,
            date: dateString
        )
        
        // Update member's stats (total, streaks, anti-streak)
        if var member = try await groupRepository.getMember(userId: userId, in: groupId) {
            // Update total check-ins
            member.totalCheckIns += 1
            
            // Calculate streaks
            let previousDate = member.lastCheckInDate
            member.lastCheckInDate = dateString
            
            // Check if this continues a streak (yesterday or today)
            if let prevDateStr = previousDate,
               let prevDate = DateUtils.dateFromString(prevDateStr),
               let currentDate = DateUtils.dateFromString(dateString) {
                
                let calendar = Calendar.current
                let daysDifference = calendar.dateComponents([.day], from: prevDate, to: currentDate).day ?? 0
                
                if daysDifference == 1 {
                    // Consecutive day - increment streak
                    member.storedStreak += 1
                } else if daysDifference == 0 {
                    member.storedStreak += 1
                } else {
                    // Gap in check-ins - restart streak
                    member.storedStreak = 1
                }
            } else {
                // First check-in or no valid previous date
                member.storedStreak = 1
            }
            
            // Update longest streak if current is higher
            if member.storedStreak > member.longestStreak {
                member.longestStreak = member.storedStreak
            }
            
            // Note: currentStreak is now a computed property that validates the streak
            // Note: currentAntiStreak is also a computed property based on lastCheckInDate
            
            try await groupRepository.updateMember(member, in: groupId)
        }
        
        // Retrieve and return the created check-in
        guard let checkIn = try await checkInRepository.getCheckIn(
            userId: userId,
            groupId: groupId,
            date: dateString
        ) else {
            throw CheckInError.checkInFailed
        }
        
        print("✅ Check-in successful for user \(userId) in group \(groupId)")
        return checkIn
    }
    
    /// Undo a check-in (within 30 minutes)
    func undoCheckIn(userId: String, groupId: String, checkIn: CheckIn) async throws {
        // Validate undo is allowed
        guard canUndo(checkIn: checkIn) else {
            throw CheckInError.undoTimeExpired
        }
        
        // Mark check-in as undone
        try await checkInRepository.undoCheckIn(
            userId: userId,
            groupId: groupId,
            date: checkIn.date
        )
        
        // Update member's stats
        if var member = try await groupRepository.getMember(userId: userId, in: groupId) {
            // Decrement total check-ins
            member.totalCheckIns = max(0, member.totalCheckIns - 1)
            
            // Decrement stored streak (but not below 0)
            member.storedStreak = max(0, member.storedStreak - 1)
            
            // Clear lastCheckInDate since we're undoing today's check-in
            // This will cause currentStreak to recalculate and show 0 (streak broken)
            // Find the previous check-in date by looking at the day before today
            let calendar = Calendar.current
            if let yesterdayDate = calendar.date(byAdding: .day, value: -1, to: Date()) {
                let yesterdayStr = DateUtils.stringFromDate(yesterdayDate)
                // Check if they checked in yesterday
                if let yesterdayCheckIn = try? await checkInRepository.getCheckIn(
                    userId: userId,
                    groupId: groupId,
                    date: yesterdayStr
                ), yesterdayCheckIn.isActive {
                    // They checked in yesterday, so set that as last check-in
                    member.lastCheckInDate = yesterdayStr
                } else {
                    // They didn't check in yesterday, clear lastCheckInDate
                    member.lastCheckInDate = nil
                }
            }
            
            // Note: We don't decrease longestStreak as it's a historical record
            // Note: currentStreak and currentAntiStreak will auto-recalculate as computed properties
            
            try await groupRepository.updateMember(member, in: groupId)
        }
        
        print("✅ Check-in undone for user \(userId) in group \(groupId)")
    }
    
    /// Get today's check-in for a user
    func getTodayCheckIn(userId: String, groupId: String) async throws -> CheckIn? {
        let dateString = DateUtils.checkInDateString()
        let checkIn = try await checkInRepository.getCheckIn(
            userId: userId,
            groupId: groupId,
            date: dateString
        )
        
        // Only return active check-ins (not undone)
        return checkIn?.isActive == true ? checkIn : nil
    }
    
    /// Get list of members who checked in today
    func getTodayWarriors(groupId: String) async throws -> [(member: GroupMember, checkIn: CheckIn)] {
        let dateString = DateUtils.checkInDateString()
        
        print("📅 Getting warriors for date: \(dateString), group: \(groupId)")
        
        // Get all check-ins for today
        let checkIns = try await checkInRepository.getGroupCheckIns(
            groupId: groupId,
            date: dateString
        )
        
        print("📝 Found \(checkIns.count) active check-ins for today")
        
        // Get member info for each check-in
        var warriors: [(member: GroupMember, checkIn: CheckIn)] = []
        
        for checkIn in checkIns {
            // Only include active check-ins
            guard checkIn.isActive else {
                print("⏭️ Skipping inactive check-in for user: \(checkIn.userId)")
                continue
            }
            
            if let member = try? await groupRepository.getMember(userId: checkIn.userId, in: groupId) {
                warriors.append((member: member, checkIn: checkIn))
                print("✅ Added warrior: \(member.user?.displayName ?? checkIn.userId)")
            } else {
                print("⚠️ Could not find member for userId: \(checkIn.userId)")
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
    
    /// Check if check-in can be undone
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

