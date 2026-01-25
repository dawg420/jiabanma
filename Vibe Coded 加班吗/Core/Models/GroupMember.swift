//
//  GroupMember.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// Group member model
struct GroupMember: Identifiable, Codable {
    let id: String // Document ID in Firestore (same as userId)
    let userId: String // User ID reference
    let groupId: String // Group ID reference
    var joinedAt: Date
    var role: MemberRole
    var totalCheckIns: Int
    var storedStreak: Int // Internal storage for streak calculation
    var longestStreak: Int
    var lastCheckInDate: String?
    
    // Joined from User collection (not stored in Firestore)
    var user: User?
    
    /// Computed property: Current valid streak
    /// Returns 0 if the streak was broken (no check-in yesterday/today)
    var currentStreak: Int {
        guard let lastDateStr = lastCheckInDate,
              let lastDate = DateUtils.dateFromString(lastDateStr) else {
            // No check-in history - no streak
            return 0
        }
        
        let todayDateStr = DateUtils.checkInDateString()
        guard let todayDate = DateUtils.dateFromString(todayDateStr) else {
            return 0
        }
        
        let calendar = Calendar.current
        let daysSinceLastCheckIn = calendar.dateComponents([.day], from: lastDate, to: todayDate).day ?? 0
        
        // Streak is valid only if last check-in was today or yesterday
        if daysSinceLastCheckIn <= 1 {
            return storedStreak
        } else {
            return 0
        }
    }
    
    /// Computed property: Days since last check-in
    /// Returns 0 if checked in today, otherwise days elapsed
    var currentAntiStreak: Int {
        guard let lastDateStr = lastCheckInDate,
              let lastDate = DateUtils.dateFromString(lastDateStr) else {
            // No check-in history - return days since joined
            let calendar = Calendar.current
            let daysSinceJoined = calendar.dateComponents([.day], from: joinedAt, to: Date()).day ?? 0
            return max(0, daysSinceJoined)
        }
        
        let todayDateStr = DateUtils.checkInDateString()
        guard let todayDate = DateUtils.dateFromString(todayDateStr) else {
            return 0
        }
        
        let calendar = Calendar.current
        let daysSinceLastCheckIn = calendar.dateComponents([.day], from: lastDate, to: todayDate).day ?? 0
        return max(0, daysSinceLastCheckIn)
    }
    
    /// Member role in group
    enum MemberRole: String, Codable {
        case admin
        case member
        
        var isAdmin: Bool {
            return self == .admin
        }
    }
    
    /// Create a new group member
    init(
        id: String,
        userId: String,
        groupId: String,
        joinedAt: Date = Date(),
        role: MemberRole = .member,
        totalCheckIns: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastCheckInDate: String? = nil,
        user: User? = nil
    ) {
        self.id = id
        self.userId = userId
        self.groupId = groupId
        self.joinedAt = joinedAt
        self.role = role
        self.totalCheckIns = totalCheckIns
        self.storedStreak = currentStreak // Store the raw streak value
        self.longestStreak = longestStreak
        self.lastCheckInDate = lastCheckInDate
        self.user = user
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case groupId
        case joinedAt
        case role
        case totalCheckIns
        case storedStreak = "currentStreak" // Map to "currentStreak" in Firestore
        case longestStreak
        case lastCheckInDate
    }
    
    /// Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "userId": userId,
            "groupId": groupId,
            "joinedAt": joinedAt,
            "role": role.rawValue,
            "totalCheckIns": totalCheckIns,
            "currentStreak": storedStreak, // Save as "currentStreak" in Firestore
            "longestStreak": longestStreak
        ]
        
        if let lastCheckInDate = lastCheckInDate {
            dict["lastCheckInDate"] = lastCheckInDate
        }
        
        return dict
    }
}
