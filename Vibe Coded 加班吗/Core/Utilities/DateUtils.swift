//
//  DateUtils.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// Utility functions for date handling
enum DateUtils {
    
    // MARK: - Date Formatters
    
    /// ISO 8601 date string formatter (YYYY-MM-DD)
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        return formatter
    }()
    
    /// Time formatter (HH:mm)
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        return formatter
    }()
    
    /// Full date time formatter
    static let fullDateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        return formatter
    }()
    
    /// Display date formatter (M月d日)
    static let displayDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        return formatter
    }()
    
    /// Display time formatter (HH:mm)
    static let displayTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        return formatter
    }()
    
    // MARK: - Date String Conversion
    
    /// Convert Date to date string (YYYY-MM-DD)
    static func dateString(from date: Date) -> String {
        return dateFormatter.string(from: date)
    }
    
    /// Convert date string (YYYY-MM-DD) to Date
    static func date(from dateString: String) -> Date? {
        return dateFormatter.date(from: dateString)
    }
    
    /// Get today's date string
    static func todayString() -> String {
        return dateString(from: Date())
    }
    
    /// Get yesterday's date string
    static func yesterdayString() -> String {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        return dateString(from: yesterday)
    }
    
    // MARK: - Check-In Time Validation
    
    /// Check if current time is within check-in window
    /// Check-in window: 18:00 (6 PM) to 03:00 (3 AM next day)
    static func isWithinCheckInWindow(at date: Date = Date()) -> Bool {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        
        // Check-in allowed from 18:00 to 23:59, or 00:00 to 03:00
        return hour >= Constants.CheckIn.startHour || hour < Constants.CheckIn.endHour
    }
    
    /// Get the date string for check-in based on current time
    /// If before 3 AM, use yesterday's date
    static func checkInDateString(for date: Date = Date()) -> String {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        
        // If it's between midnight and 3 AM, use yesterday's date
        if hour < Constants.CheckIn.endHour {
            let yesterday = calendar.date(byAdding: .day, value: -1, to: date)!
            return dateString(from: yesterday)
        }
        
        return dateString(from: date)
    }
    
    // MARK: - Time Difference
    
    /// Calculate minutes between two dates
    static func minutesBetween(_ date1: Date, and date2: Date) -> Int {
        let difference = abs(date1.timeIntervalSince(date2))
        return Int(difference / 60)
    }
    
    /// Check if time elapsed is within undo limit
    static func canUndo(checkInTime: Date, currentTime: Date = Date()) -> Bool {
        let minutes = minutesBetween(checkInTime, and: currentTime)
        return minutes <= Constants.CheckIn.undoTimeLimit
    }
    
    // MARK: - Display Formatting
    
    /// Format date for display (M月d日)
    static func displayDate(from date: Date) -> String {
        return displayDateFormatter.string(from: date)
    }
    
    /// Format time for display (HH:mm)
    static func displayTime(from date: Date) -> String {
        return displayTimeFormatter.string(from: date)
    }
    
    /// Relative time string (e.g., "刚刚", "5分钟前", "1小时前")
    static func relativeTimeString(from date: Date, to currentDate: Date = Date()) -> String {
        let difference = currentDate.timeIntervalSince(date)
        let minutes = Int(difference / 60)
        let hours = Int(difference / 3600)
        let days = Int(difference / 86400)
        
        if minutes < 1 {
            return "刚刚"
        } else if minutes < 60 {
            return "\(minutes)分钟前"
        } else if hours < 24 {
            return "\(hours)小时前"
        } else if days < 7 {
            return "\(days)天前"
        } else {
            return displayDate(from: date)
        }
    }
    
    // MARK: - Calendar Utilities
    
    /// Get the start of day for a given date
    static func startOfDay(for date: Date = Date()) -> Date {
        return Calendar.current.startOfDay(for: date)
    }
    
    /// Get the end of day for a given date
    static func endOfDay(for date: Date = Date()) -> Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay(for: date))!
    }
    
    /// Check if two dates are on the same day
    static func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        return Calendar.current.isDate(date1, inSameDayAs: date2)
    }
    
    /// Get date range for current week
    static func currentWeekRange() -> (start: Date, end: Date) {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        
        // In China, week starts on Monday (weekday 2)
        let daysFromMonday = (weekday == 1) ? 6 : weekday - 2
        
        let startOfWeek = calendar.date(byAdding: .day, value: -daysFromMonday, to: today)!
        let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek)!
        
        return (start: startOfDay(for: startOfWeek), end: endOfDay(for: endOfWeek))
    }
    
    /// Get date range for current month
    static func currentMonthRange() -> (start: Date, end: Date) {
        let calendar = Calendar.current
        let today = Date()
        
        let components = calendar.dateComponents([.year, .month], from: today)
        let startOfMonth = calendar.date(from: components)!
        
        var endComponents = DateComponents()
        endComponents.month = 1
        endComponents.second = -1
        let endOfMonth = calendar.date(byAdding: endComponents, to: startOfMonth)!
        
        return (start: startOfMonth, end: endOfMonth)
    }
    
    /// Generate array of date strings for a range
    static func dateStrings(from startDate: Date, to endDate: Date) -> [String] {
        var dates: [String] = []
        var currentDate = startDate
        
        while currentDate <= endDate {
            dates.append(dateString(from: currentDate))
            currentDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return dates
    }
}
