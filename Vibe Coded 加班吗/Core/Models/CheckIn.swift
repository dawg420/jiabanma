//
//  CheckIn.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// Check-in model
struct CheckIn: Identifiable, Codable {
    var id: String { "\(userId)_\(groupId)_\(date)" }
    let userId: String
    let groupId: String
    let date: String // YYYY-MM-DD format
    var checkedInAt: Date
    var undoneAt: Date?
    
    /// Check if check-in is active (not undone)
    var isActive: Bool {
        return undoneAt == nil
    }
    
    /// Create a new check-in
    init(
        userId: String,
        groupId: String,
        date: String,
        checkedInAt: Date = Date(),
        undoneAt: Date? = nil
    ) {
        self.userId = userId
        self.groupId = groupId
        self.date = date
        self.checkedInAt = checkedInAt
        self.undoneAt = undoneAt
    }
    
    /// Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "checkedInAt": checkedInAt
        ]
        
        if let undoneAt = undoneAt {
            dict["undoneAt"] = undoneAt
        }
        
        return dict
    }
}
