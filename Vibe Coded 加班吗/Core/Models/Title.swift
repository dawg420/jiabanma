//
//  Title.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// Title model for gamification
struct Title: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let type: TitleType
    let threshold: Int
    
    /// Type of title
    enum TitleType {
        case streak      // Consecutive overtime days
        case antiStreak  // Consecutive non-overtime days
        case milestone   // Total check-ins milestone
    }
    
    /// Create a title
    init(
        id: String,
        name: String,
        emoji: String,
        description: String,
        type: TitleType,
        threshold: Int
    ) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.description = description
        self.type = type
        self.threshold = threshold
    }
}
