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
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone.current
        return formatter
    }()
    
    /// Time formatter for display
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone.current
        return formatter
    }()
    
    // MARK: - Check-In Date Logic
    
    /// Get the check-in date string for the current moment
    /// For check-ins between midnight and endHour (e.g., 3 AM), returns previous day's date
    /// This is because check-in window spans across midnight
    static func checkInDateString() -> String {
        let now = Date()
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)
        
        // If it's after midnight but before endHour, this counts as yesterday's check-in
        if hour < Constants.CheckIn.endHour {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: now) else {
                return dateFormatter.string(from: now)
            }
            return dateFormatter.string(from: yesterday)
        }
        
        return dateFormatter.string(from: now)
    }
    
    /// Convert a date string (YYYY-MM-DD) to a Date object
    static func dateFromString(_ dateString: String) -> Date? {
        return dateFormatter.date(from: dateString)
    }
    
    /// Convert a Date to a date string (YYYY-MM-DD)
    static func stringFromDate(_ date: Date) -> String {
        return dateFormatter.string(from: date)
    }
    
    // MARK: - Check-In Window Validation
    
    /// Check if current time is within check-in window
    /// Window is from startHour (e.g., 18:00) to endHour next day (e.g., 03:00)
    static func isWithinCheckInWindow() -> Bool {
        let now = Date()
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)
        
        let startHour = Constants.CheckIn.startHour
        let endHour = Constants.CheckIn.endHour
        
        // If start hour is greater than end hour, window spans midnight
        if startHour > endHour {
            // Can check in if: hour >= startHour OR hour < endHour
            return hour >= startHour || hour < endHour
        } else {
            // Normal window within same day
            return hour >= startHour && hour < endHour
        }
    }
    
    // MARK: - Undo Logic
    
    /// Check if a check-in can be undone (within time limit)
    static func canUndo(checkInTime: Date) -> Bool {
        let now = Date()
        let timeSinceCheckIn = now.timeIntervalSince(checkInTime)
        let undoTimeLimit = TimeInterval(Constants.CheckIn.undoTimeLimit * 60) // Convert minutes to seconds
        
        return timeSinceCheckIn <= undoTimeLimit
    }
    
    // MARK: - Display Formatting
    
    /// Get a relative date string (今天, 昨天, etc.)
    static func relativeDate(from date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else if calendar.isDateInTomorrow(date) {
            return "明天"
        } else {
            return displayDate(from: date)
        }
    }
}
