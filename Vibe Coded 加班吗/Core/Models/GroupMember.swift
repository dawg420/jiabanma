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
    var currentStreak: Int
    var longestStreak: Int
    var currentAntiStreak: Int
    var lastCheckInDate: String?
    
    // Joined from User collection (not stored in Firestore)
    var user: User?
    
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
        currentAntiStreak: Int = 0,
        lastCheckInDate: String? = nil,
        user: User? = nil
    ) {
        self.id = id
        self.userId = userId
        self.groupId = groupId
        self.joinedAt = joinedAt
        self.role = role
        self.totalCheckIns = totalCheckIns
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.currentAntiStreak = currentAntiStreak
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
        case currentStreak
        case longestStreak
        case currentAntiStreak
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
            "currentStreak": currentStreak,
            "longestStreak": longestStreak,
            "currentAntiStreak": currentAntiStreak
        ]
        
        if let lastCheckInDate = lastCheckInDate {
            dict["lastCheckInDate"] = lastCheckInDate
        }
        
        return dict
    }
}
