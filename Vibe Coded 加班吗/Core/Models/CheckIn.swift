//
//  CheckIn.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system
//

import Foundation
import FirebaseFirestore

/// Check-in model - represents a single check-in entry in the stack
/// Path: Groups/{groupId}/Members/{memberId}/CheckIns/{date}
struct CheckIn: Identifiable, Codable, Comparable {
    /// The date string (YYYY-MM-DD) - also used as document ID
    let date: String
    
    /// Timestamp when the check-in was recorded
    let checkedInAt: Date
    
    /// Identifiable conformance - use date as ID
    var id: String { date }
    
    /// Create a new check-in for today
    init(date: String = DateUtils.checkInDateString(), checkedInAt: Date = Date()) {
        self.date = date
        self.checkedInAt = checkedInAt
    }
    
    /// Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        return [
            "date": date,
            "checkedInAt": Timestamp(date: checkedInAt)
        ]
    }
    
    /// Parse from Firestore data
    static func from(data: [String: Any], documentId: String) -> CheckIn? {
        guard let checkedInAtTimestamp = data["checkedInAt"] as? Timestamp else {
            return nil
        }
        
        // Use document ID as date if "date" field is missing
        let date = data["date"] as? String ?? documentId
        
        return CheckIn(
            date: date,
            checkedInAt: checkedInAtTimestamp.dateValue()
        )
    }
    
    /// Comparable - sort by date descending (newest first)
    static func < (lhs: CheckIn, rhs: CheckIn) -> Bool {
        return lhs.date > rhs.date // Descending order
    }
}

// MARK: - Check-In Stack Utilities

extension Array where Element == CheckIn {
    
    /// Get the most recent check-in (top of stack)
    var top: CheckIn? {
        return self.sorted().first
    }
    
    var sortedDates: [String] {
        return self.map { $0.date }.sorted(by: >)
    }
    
    /// Calculate current streak from the stack
    /// Returns consecutive days at top of stack IF todayDate - top <= 1 day
    var currentStreak: Int {
        let sortedCheckIns = self.sorted()
        guard !sortedCheckIns.isEmpty else { return 0 }
        
        let todayStr = DateUtils.checkInDateString()
        guard let todayDate = DateUtils.dateFromString(todayStr),
              let topDateStr = sortedCheckIns.first?.date,
              let topDate = DateUtils.dateFromString(topDateStr) else {
            return 0
        }
        
        // Check if top of stack is within 1 day of today
        let calendar = Calendar.current
        let daysSinceTop = calendar.dateComponents([.day], from: topDate, to: todayDate).day ?? 0
        
        // If more than 1 day gap, streak is broken
        if daysSinceTop > 1 {
            return 0
        }
        
        // Count consecutive days from top
        var streak = 1
        var previousDate = topDate
        
        for i in 1..<sortedCheckIns.count {
            guard let currentDate = DateUtils.dateFromString(sortedCheckIns[i].date) else {
                break
            }
            
            let daysBetween = calendar.dateComponents([.day], from: currentDate, to: previousDate).day ?? 0
            
            // Check if consecutive (exactly 1 day apart)
            if daysBetween == 1 {
                streak += 1
                previousDate = currentDate
            } else {
                // Gap found, stop counting
                break
            }
        }
        
        return streak
    }
    
    /// Calculate anti-streak (days since last check-in)
    /// Returns max(todayDate - top - 1, 0)
    func currentAntiStreak(joinedAt: Date) -> Int {
        let todayStr = DateUtils.checkInDateString()
        guard let todayDate = DateUtils.dateFromString(todayStr) else {
            return 0
        }
        
        let calendar = Calendar.current
        
        // If no check-ins, return days since joined
        guard let topDateStr = self.sorted().first?.date,
              let topDate = DateUtils.dateFromString(topDateStr) else {
            let daysSinceJoined = calendar.dateComponents([.day], from: joinedAt, to: todayDate).day ?? 0
            return Swift.max(0, daysSinceJoined)
        }
        
        // Calculate days since last check-in minus 1 (the check-in day itself doesn't count)
        let daysSinceTop = calendar.dateComponents([.day], from: topDate, to: todayDate).day ?? 0
        return Swift.max(0, daysSinceTop - 1)
    }
    
    /// Get longest streak from all check-ins
    var longestStreak: Int {
        let sortedCheckIns = self.sorted()
        guard !sortedCheckIns.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        var maxStreak = 1
        var currentStreakCount = 1
        var previousDate: Date? = nil
        
        for checkIn in sortedCheckIns {
            guard let currentDate = DateUtils.dateFromString(checkIn.date) else {
                continue
            }
            
            if let prevDate = previousDate {
                let daysBetween = calendar.dateComponents([.day], from: currentDate, to: prevDate).day ?? 0
                
                if daysBetween == 1 {
                    currentStreakCount += 1
                    maxStreak = Swift.max(maxStreak, currentStreakCount)
                } else {
                    currentStreakCount = 1
                }
            }
            
            previousDate = currentDate
        }
        
        return maxStreak
    }
}
