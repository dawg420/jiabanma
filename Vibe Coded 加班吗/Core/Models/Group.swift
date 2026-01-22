//
//  Group.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// Group model
struct Group: Identifiable, Codable, Equatable, Hashable {
    let id: String
    var name: String
    var description: String?
    var inviteCode: String
    var createdBy: String
    var createdAt: Date
    var memberCount: Int
    var checkInStartHour: Int
    
    /// Create a new group
    init(
        id: String = UUID().uuidString,
        name: String,
        description: String? = nil,
        inviteCode: String = "",
        createdBy: String,
        createdAt: Date = Date(),
        memberCount: Int = 1,
        checkInStartHour: Int = Constants.CheckIn.startHour
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.inviteCode = inviteCode
        self.createdBy = createdBy
        self.createdAt = createdAt
        self.memberCount = memberCount
        self.checkInStartHour = checkInStartHour
    }
    
    /// Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "name": name,
            "inviteCode": inviteCode,
            "createdBy": createdBy,
            "createdAt": createdAt,
            "memberCount": memberCount,
            "checkInStartHour": checkInStartHour
        ]
        
        if let description = description {
            dict["description"] = description
        }
        
        return dict
    }
}
