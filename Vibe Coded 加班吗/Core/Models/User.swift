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
    
    /// Create a new user
    init(
        id: String,
        displayName: String,
        phoneNumber: String,
        avatarURL: String? = nil,
        bio: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        fcmToken: String? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.phoneNumber = phoneNumber
        self.avatarURL = avatarURL
        self.bio = bio
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.fcmToken = fcmToken
    }
    
    /// Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "displayName": displayName,
            "phoneNumber": phoneNumber,
            "createdAt": createdAt,
            "updatedAt": updatedAt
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
