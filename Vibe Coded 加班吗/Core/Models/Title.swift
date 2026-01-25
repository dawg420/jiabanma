//
//  Title.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import Foundation

/// Title model for gamification
/// Titles are COMPUTED based on member stats - never stored in database
struct Title: Identifiable, Equatable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let type: TitleType
    let threshold: Int
    
    /// Type of title
    enum TitleType: String, Codable {
        case streak      // Consecutive 加班 days (currentStreak)
        case antiStreak  // Consecutive non-加班 days (currentAntiStreak)
        case milestone   // Total check-ins milestone (totalCheckIns)
    }
    
    /// Full display name with emoji
    var displayName: String {
        return "\(emoji) \(name)"
    }
    
    /// Compare titles for equality (by ID)
    static func == (lhs: Title, rhs: Title) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - Predefined Titles

extension Title {
    
    /// All overtime streak titles (加班连续)
    /// Requirements:
    /// - Based on currentStreak (consecutive 加班 days)
    /// - Thresholds: 3, 5, 7, 10, 15, 30 days
    static let streakTitles: [Title] = [
        Title(
            id: "streak_3",
            name: "卷王学徒",
            emoji: "📚",
            description: "连续加班3天",
            type: .streak,
            threshold: 3
        ),
        Title(
            id: "streak_5",
            name: "内卷先锋",
            emoji: "⚔️",
            description: "连续加班5天",
            type: .streak,
            threshold: 5
        ),
        Title(
            id: "streak_7",
            name: "牛马本马",
            emoji: "🐴",
            description: "连续加班7天",
            type: .streak,
            threshold: 7
        ),
        Title(
            id: "streak_10",
            name: "加班战神",
            emoji: "⚡",
            description: "连续加班10天",
            type: .streak,
            threshold: 10
        ),
        Title(
            id: "streak_15",
            name: "007传奇",
            emoji: "🕴️",
            description: "连续加班15天",
            type: .streak,
            threshold: 15
        ),
        Title(
            id: "streak_30",
            name: "永动机",
            emoji: "🔄",
            description: "连续加班30天",
            type: .streak,
            threshold: 30
        )
    ]
    
    /// All anti-streak titles (摸鱼连续)
    /// Requirements:
    /// - Based on currentAntiStreak (consecutive days NOT 加班)
    /// - Thresholds: 3, 5, 7, 10, 15, 30 days
    static let antiStreakTitles: [Title] = [
        Title(
            id: "anti_3",
            name: "摸鱼达人",
            emoji: "🐟",
            description: "连续摸鱼3天",
            type: .antiStreak,
            threshold: 3
        ),
        Title(
            id: "anti_5",
            name: "躺平先锋",
            emoji: "🛋️",
            description: "连续躺平5天",
            type: .antiStreak,
            threshold: 5
        ),
        Title(
            id: "anti_7",
            name: "带薪拉屎王",
            emoji: "👑",
            description: "连续摸鱼7天",
            type: .antiStreak,
            threshold: 7
        ),
        Title(
            id: "anti_10",
            name: "人间清醒",
            emoji: "🧘",
            description: "连续摸鱼10天",
            type: .antiStreak,
            threshold: 10
        ),
        Title(
            id: "anti_15",
            name: "老板克星",
            emoji: "💀",
            description: "连续摸鱼15天",
            type: .antiStreak,
            threshold: 15
        ),
        Title(
            id: "anti_30",
            name: "已财务自由",
            emoji: "💰",
            description: "连续摸鱼30天",
            type: .antiStreak,
            threshold: 30
        )
    ]
    
    /// All milestone badges (总加班里程碑)
    /// Requirements:
    /// - Based on totalCheckIns (all-time check-ins)
    /// - Thresholds: 1, 10, 50, 100, 365
    /// NOTE: Milestone badges are for future phases (Phase 6)
    /// For Phase 5, we only focus on current title (streak/anti-streak)
    static let milestoneBadges: [Title] = [
        Title(
            id: "milestone_1",
            name: "入坑了",
            emoji: "🕳️",
            description: "完成首次打卡",
            type: .milestone,
            threshold: 1
        ),
        Title(
            id: "milestone_10",
            name: "小韭菜",
            emoji: "🌱",
            description: "累计打卡10天",
            type: .milestone,
            threshold: 10
        ),
        Title(
            id: "milestone_50",
            name: "老韭菜",
            emoji: "🥬",
            description: "累计打卡50天",
            type: .milestone,
            threshold: 50
        ),
        Title(
            id: "milestone_100",
            name: "铁人",
            emoji: "🦾",
            description: "累计打卡100天",
            type: .milestone,
            threshold: 100
        ),
        Title(
            id: "milestone_365",
            name: "年度牛马",
            emoji: "🏆",
            description: "累计打卡365天",
            type: .milestone,
            threshold: 365
        )
    ]
    
    /// Get all available titles (for reference/display)
    static var allTitles: [Title] {
        return streakTitles + antiStreakTitles + milestoneBadges
    }
}
