//
//  User.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// User model
struct User: Identifiable, Codable, Equatable {
    let id: String
    var displayName: String
    var phoneNumber: String
    var avatarURL: String?
    var bio: String?
    var createdAt: Date
    var updatedAt: Date
    var fcmToken: String?
    
    // MARK: - Aggregated Stats (max across all groups)
    
    /// Maximum total check-ins across all groups
    var totalCheckIns: Int
    
    /// Maximum current streak across all groups
    var currentStreak: Int
    
    /// Maximum longest streak across all groups
    var longestStreak: Int
    
    /// Array of group IDs the user belongs to
    var groupIds: [String]
    
    /// Number of groups the user belongs to
    var groupCount: Int {
        return groupIds.count
    }
    
    /// Create a new user
    init(
        id: String,
        displayName: String,
        phoneNumber: String,
        avatarURL: String? = nil,
        bio: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        fcmToken: String? = nil,
        totalCheckIns: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        groupIds: [String] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.phoneNumber = phoneNumber
        self.avatarURL = avatarURL
        self.bio = bio
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.fcmToken = fcmToken
        self.totalCheckIns = totalCheckIns
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.groupIds = groupIds
    }
    
    /// Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "displayName": displayName,
            "phoneNumber": phoneNumber,
            "createdAt": createdAt,
            "updatedAt": updatedAt,
            "totalCheckIns": totalCheckIns,
            "currentStreak": currentStreak,
            "longestStreak": longestStreak,
            "groupIds": groupIds
        ]
        
        if let avatarURL = avatarURL {
            dict["avatarURL"] = avatarURL
        }
        
        if let bio = bio {
            dict["bio"] = bio
        }
        
        if let fcmToken = fcmToken {
            dict["fcmToken"] = fcmToken
        }
        
        return dict
    }
}
