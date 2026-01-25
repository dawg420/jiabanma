//
//  GroupMember.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system - no stored streaks
//

import Foundation

/// Group member model
/// Streaks are COMPUTED from the check-in stack, not stored
struct GroupMember: Identifiable, Codable {
    let id: String // Document ID in Firestore (same as userId)
    let userId: String // User ID reference
    let groupId: String // Group ID reference
    var joinedAt: Date
    var role: MemberRole
    
    // Check-in stack - loaded separately, not stored in member document
    // This is populated by the repository when fetching members
    var checkIns: [CheckIn] = []
    
    // Joined from User collection (not stored in Firestore)
    var user: User?
    
    // MARK: - Computed Properties (from check-in stack)
    
    /// Total number of check-ins
    var totalCheckIns: Int {
        return checkIns.count
    }
    
    /// Current streak - consecutive days at top of stack if within 1 day of today
    var currentStreak: Int {
        return checkIns.currentStreak
    }
    
    /// Longest streak ever achieved
    var longestStreak: Int {
        return checkIns.longestStreak
    }
    
    /// Current anti-streak - days since last check-in
    var currentAntiStreak: Int {
        return checkIns.currentAntiStreak(joinedAt: joinedAt)
    }
    
    /// Last check-in date (top of stack)
    var lastCheckInDate: String? {
        return checkIns.top?.date
    }
    
    /// Check if member has checked in today
    var hasCheckedInToday: Bool {
        let todayStr = DateUtils.checkInDateString()
        return checkIns.contains { $0.date == todayStr }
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
        checkIns: [CheckIn] = [],
        user: User? = nil
    ) {
        self.id = id
        self.userId = userId
        self.groupId = groupId
        self.joinedAt = joinedAt
        self.role = role
        self.checkIns = checkIns
        self.user = user
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case groupId
        case joinedAt
        case role
        // Note: checkIns and user are NOT encoded/decoded from Firestore
        // They are populated separately
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // id may not be in document data - use userId as fallback
        // The actual document ID will be set by the repository
        let decodedUserId = try container.decode(String.self, forKey: .userId)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? decodedUserId
        userId = decodedUserId
        groupId = try container.decode(String.self, forKey: .groupId)
        joinedAt = try container.decode(Date.self, forKey: .joinedAt)
        role = try container.decode(MemberRole.self, forKey: .role)
        checkIns = []
        user = nil
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userId, forKey: .userId)
        try container.encode(groupId, forKey: .groupId)
        try container.encode(joinedAt, forKey: .joinedAt)
        try container.encode(role, forKey: .role)
        // Note: checkIns and user are NOT encoded
    }
    
    /// Convert to dictionary for Firestore (minimal - no computed fields)
    func toDictionary() -> [String: Any] {
        return [
            "userId": userId,
            "groupId": groupId,
            "joinedAt": joinedAt,
            "role": role.rawValue
        ]
    }
}

// MARK: - Equatable

extension GroupMember: Equatable {
    static func == (lhs: GroupMember, rhs: GroupMember) -> Bool {
        return lhs.id == rhs.id && lhs.userId == rhs.userId && lhs.groupId == rhs.groupId
    }
}

// MARK: - Hashable

extension GroupMember: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
