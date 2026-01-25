//
//  TitleService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//  Updated: Stack-based check-in system - uses computed stats
//

import Foundation

/// Protocol for title computation service
/// Titles are COMPUTED from member's check-in stack, not stored
protocol TitleServiceProtocol {
    /// Get the current active title for a member
    func getCurrentTitle(for member: GroupMember) -> Title?
    
    /// Get all titles the member has earned
    func getAllEarnedTitles(for member: GroupMember) -> [Title]
    
    /// Get the highest milestone badge earned
    func getMilestoneBadge(for member: GroupMember) -> Title?
    
    /// Check if member just earned a new title
    func checkTitleChange(
        previousStreak: Int,
        previousAntiStreak: Int,
        newStreak: Int,
        newAntiStreak: Int
    ) -> TitleChange?
}

/// Title change information
struct TitleChange {
    let previousTitle: Title?
    let newTitle: Title?
    let isUpgrade: Bool
    
    var hasChanged: Bool {
        return previousTitle?.id != newTitle?.id
    }
}

/// Service for computing titles based on member statistics
/// Stats are computed from the member's check-in stack
class TitleService: TitleServiceProtocol {
    
    // MARK: - Properties
    
    private let streakTitles: [Title]
    private let antiStreakTitles: [Title]
    private let milestoneBadges: [Title]
    
    // MARK: - Initialization
    
    init() {
        self.streakTitles = Title.streakTitles.sorted { $0.threshold < $1.threshold }
        self.antiStreakTitles = Title.antiStreakTitles.sorted { $0.threshold < $1.threshold }
        self.milestoneBadges = Title.milestoneBadges.sorted { $0.threshold < $1.threshold }
    }
    
    // MARK: - Public Methods
    
    /// Get the current active title for a member
    /// Uses computed stats from check-in stack
    func getCurrentTitle(for member: GroupMember) -> Title? {
        // Priority 1: Active overtime streak
        if member.currentStreak >= 3 {
            return getHighestEarnedTitle(from: streakTitles, score: member.currentStreak)
        }
        
        // Priority 2: Active anti-streak (摸鱼)
        if member.currentAntiStreak >= 3 {
            return getHighestEarnedTitle(from: antiStreakTitles, score: member.currentAntiStreak)
        }
        
        return nil
    }
    
    /// Get all titles the member has earned
    func getAllEarnedTitles(for member: GroupMember) -> [Title] {
        var earnedTitles: [Title] = []
        
        if member.currentStreak >= 3 {
            let earned = streakTitles.filter { $0.threshold <= member.currentStreak }
            earnedTitles.append(contentsOf: earned)
        }
        
        if member.currentAntiStreak >= 3 {
            let earned = antiStreakTitles.filter { $0.threshold <= member.currentAntiStreak }
            earnedTitles.append(contentsOf: earned)
        }
        
        return earnedTitles
    }
    
    /// Get the highest milestone badge earned
    func getMilestoneBadge(for member: GroupMember) -> Title? {
        return getHighestEarnedTitle(from: milestoneBadges, score: member.totalCheckIns)
    }
    
    /// Check if title changed between previous and new stats
    func checkTitleChange(
        previousStreak: Int,
        previousAntiStreak: Int,
        newStreak: Int,
        newAntiStreak: Int
    ) -> TitleChange? {
        let previousTitle = computeTitle(streak: previousStreak, antiStreak: previousAntiStreak)
        let newTitle = computeTitle(streak: newStreak, antiStreak: newAntiStreak)
        
        let isUpgrade = determineIfUpgrade(
            previous: previousTitle,
            new: newTitle,
            previousStreak: previousStreak,
            newStreak: newStreak
        )
        
        return TitleChange(
            previousTitle: previousTitle,
            newTitle: newTitle,
            isUpgrade: isUpgrade
        )
    }
    
    // MARK: - Private Helper Methods
    
    private func getHighestEarnedTitle(from titles: [Title], score: Int) -> Title? {
        let earnedTitles = titles.filter { $0.threshold <= score }
        return earnedTitles.last
    }
    
    /// Compute title from raw stats (for title change detection)
    private func computeTitle(streak: Int, antiStreak: Int) -> Title? {
        if streak >= 3 {
            return getHighestEarnedTitle(from: streakTitles, score: streak)
        }
        
        if antiStreak >= 3 {
            return getHighestEarnedTitle(from: antiStreakTitles, score: antiStreak)
        }
        
        return nil
    }
    
    private func determineIfUpgrade(
        previous: Title?,
        new: Title?,
        previousStreak: Int,
        newStreak: Int
    ) -> Bool {
        guard let previousTitle = previous else {
            return new != nil
        }
        
        guard let newTitle = new else {
            return false
        }
        
        // Streak titles are "better" than anti-streak titles
        if previousTitle.type == .antiStreak && newTitle.type == .streak {
            return true
        }
        
        if previousTitle.type == .streak && newTitle.type == .antiStreak {
            return false
        }
        
        // Same type - compare thresholds
        return newTitle.threshold > previousTitle.threshold
    }
}

// MARK: - Testing Helpers

#if DEBUG
extension TitleService {
    func titleForStreak(_ streak: Int) -> Title? {
        return getHighestEarnedTitle(from: streakTitles, score: streak)
    }
    
    func titleForAntiStreak(_ antiStreak: Int) -> Title? {
        return getHighestEarnedTitle(from: antiStreakTitles, score: antiStreak)
    }
    
    var allStreakTitles: [Title] {
        return streakTitles
    }
    
    var allAntiStreakTitles: [Title] {
        return antiStreakTitles
    }
}
#endif
