//
//  TitleService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import Foundation

/// Protocol for title computation service
/// IMPORTANT: Titles are COMPUTED, not stored in database
protocol TitleServiceProtocol {
    /// Get the current active title for a member
    /// Returns nil if member doesn't meet any title requirements
    func getCurrentTitle(for member: GroupMember) -> Title?
    
    /// Get all titles the member has earned (streak + anti-streak if both ≥3)
    /// Used for display/testing purposes
    func getAllEarnedTitles(for member: GroupMember) -> [Title]
    
    /// Get the highest milestone badge earned
    func getMilestoneBadge(for member: GroupMember) -> Title?
    
    /// Check if member just earned a new title (by comparing previous stats)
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
    let isUpgrade: Bool // True if new title is better/higher threshold
    
    var hasChanged: Bool {
        return previousTitle?.id != newTitle?.id
    }
}

/// Service for computing titles based on member statistics
/// Follows SOLID principles:
/// - Single Responsibility: Only computes titles
/// - Open/Closed: Can extend with new title providers without modifying existing code
/// - Liskov Substitution: Conforms to TitleServiceProtocol
/// - Interface Segregation: Protocol only exposes necessary methods
/// - Dependency Inversion: Depends on abstractions (protocol)
class TitleService: TitleServiceProtocol {
    
    // MARK: - Properties
    
    /// All available streak titles (sorted by threshold ascending)
    private let streakTitles: [Title]
    
    /// All available anti-streak titles (sorted by threshold ascending)
    private let antiStreakTitles: [Title]
    
    /// All available milestone badges (sorted by threshold ascending)
    private let milestoneBadges: [Title]
    
    // MARK: - Initialization
    
    init() {
        // Sort titles by threshold for efficient lookup
        self.streakTitles = Title.streakTitles.sorted { $0.threshold < $1.threshold }
        self.antiStreakTitles = Title.antiStreakTitles.sorted { $0.threshold < $1.threshold }
        self.milestoneBadges = Title.milestoneBadges.sorted { $0.threshold < $1.threshold }
    }
    
    // MARK: - Public Methods
    
    /// Get the current active title for a member
    ///
    /// Priority logic (as per features.md Section 7.4):
    /// 1. If currentStreak >= 3 → Return highest streak title earned
    /// 2. Else if currentAntiStreak >= 3 → Return highest anti-streak title earned
    /// 3. Else → Return nil (no title)
    ///
    /// Note: Milestone badges are not considered "current title" for Phase 5
    /// They will be shown as separate achievements in Phase 6
    func getCurrentTitle(for member: GroupMember) -> Title? {
        // Priority 1: Active overtime streak
        print("Getting current title! \(member.currentStreak)")
        if member.currentStreak >= 3 {
            return getHighestEarnedTitle(from: streakTitles, score: member.currentStreak)
        }
        
        // Priority 2: Active anti-streak (摸鱼)
        if member.currentAntiStreak >= 3 {
            return getHighestEarnedTitle(from: antiStreakTitles, score: member.currentAntiStreak)
        }
        
        // No active streak or anti-streak meeting minimum threshold
        return nil
    }
    
    /// Get all titles the member has earned
    /// Used for testing and future "achievements" display
    func getAllEarnedTitles(for member: GroupMember) -> [Title] {
        var earnedTitles: [Title] = []
        
        // Add earned streak titles
        if member.currentStreak >= 3 {
            let earned = streakTitles.filter { $0.threshold <= member.currentStreak }
            earnedTitles.append(contentsOf: earned)
        }
        
        // Add earned anti-streak titles
        if member.currentAntiStreak >= 3 {
            let earned = antiStreakTitles.filter { $0.threshold <= member.currentAntiStreak }
            earnedTitles.append(contentsOf: earned)
        }
        
        return earnedTitles
    }
    
    /// Get the highest milestone badge earned
    /// Based on totalCheckIns (all-time count)
    func getMilestoneBadge(for member: GroupMember) -> Title? {
        return getHighestEarnedTitle(from: milestoneBadges, score: member.totalCheckIns)
    }
    
    /// Check if title changed between previous and new stats
    ///
    /// Usage: Call this after check-in or undo to detect title changes
    /// Returns TitleChange with previous/new titles and upgrade status
    func checkTitleChange(
        previousStreak: Int,
        previousAntiStreak: Int,
        newStreak: Int,
        newAntiStreak: Int
    ) -> TitleChange? {
        // Create temporary member objects for title computation
        let previousMember = createTempMember(
            streak: previousStreak,
            antiStreak: previousAntiStreak
        )
        let newMember = createTempMember(
            streak: newStreak,
            antiStreak: newAntiStreak
        )
        
        let previousTitle = getCurrentTitle(for: previousMember)
        let newTitle = getCurrentTitle(for: newMember)
        
        // Determine if this is an upgrade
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
    
    /// Get the highest title earned from a list of titles
    /// Returns the title with the highest threshold that the score meets
    private func getHighestEarnedTitle(from titles: [Title], score: Int) -> Title? {
        // Filter titles where threshold is met or exceeded
        let earnedTitles = titles.filter { $0.threshold <= score }
        
        // Return the one with highest threshold
        // Since titles are sorted by threshold ascending, last one is highest
        return earnedTitles.last
    }
    
    /// Create a temporary member for title computation
    /// Used in checkTitleChange to avoid creating full GroupMember objects
    private func createTempMember(streak: Int, antiStreak: Int) -> GroupMember {
        // Create a minimal GroupMember with only stats we need
        // Note: We can't directly set computed properties, so we manipulate
        // storedStreak and lastCheckInDate to achieve desired computed values
        
        let todayStr = DateUtils.checkInDateString()
        
        // To get desired currentStreak, we set:
        // - storedStreak = desired value
        // - lastCheckInDate = today (so computed property returns storedStreak)
        
        // To get desired currentAntiStreak, we set:
        // - lastCheckInDate to X days ago
        // But this conflicts with streak computation...
        
        // Workaround: Since we only compute ONE title at a time (priority: streak > anti-streak),
        // we can safely use the following logic:
        
        var member = GroupMember(
            id: "temp",
            userId: "temp",
            groupId: "temp",
            joinedAt: Date(),
            role: .member,
            totalCheckIns: 0,
            currentStreak: streak, // This sets storedStreak via init
            longestStreak: 0,
            lastCheckInDate: nil
        )
        
        // If we want streak to show, set lastCheckInDate to today
        if streak > 0 {
            member.lastCheckInDate = todayStr
        } else if antiStreak > 0 {
            // If we want anti-streak to show, set lastCheckInDate to antiStreak days ago
            if let pastDate = Calendar.current.date(byAdding: .day, value: -antiStreak, to: Date()) {
                member.lastCheckInDate = DateUtils.stringFromDate(pastDate)
            }
        }
        
        return member
    }
    
    /// Determine if a title change is an upgrade or downgrade
    /// Upgrade = higher threshold or switch from anti-streak to streak
    private func determineIfUpgrade(
        previous: Title?,
        new: Title?,
        previousStreak: Int,
        newStreak: Int
    ) -> Bool {
        // No previous title → definitely an upgrade if we have a new title
        guard let previousTitle = previous else {
            return new != nil
        }
        
        // No new title → definitely a downgrade
        guard let newTitle = new else {
            return false
        }
        
        // Both titles exist - compare them
        
        // Rule 1: Streak titles are "better" than anti-streak titles
        if previousTitle.type == .antiStreak && newTitle.type == .streak {
            return true // Switched from 摸鱼 to 加班 - upgrade!
        }
        
        if previousTitle.type == .streak && newTitle.type == .antiStreak {
            return false // Switched from 加班 to 摸鱼 - downgrade
        }
        
        // Rule 2: Same type - compare thresholds
        return newTitle.threshold > previousTitle.threshold
    }
}

// MARK: - Testing Helpers

#if DEBUG
extension TitleService {
    /// Get title for a given streak value (for testing)
    func titleForStreak(_ streak: Int) -> Title? {
        return getHighestEarnedTitle(from: streakTitles, score: streak)
    }
    
    /// Get title for a given anti-streak value (for testing)
    func titleForAntiStreak(_ antiStreak: Int) -> Title? {
        return getHighestEarnedTitle(from: antiStreakTitles, score: antiStreak)
    }
    
    /// Get all streak titles (for testing)
    var allStreakTitles: [Title] {
        return streakTitles
    }
    
    /// Get all anti-streak titles (for testing)
    var allAntiStreakTitles: [Title] {
        return antiStreakTitles
    }
}
#endif
