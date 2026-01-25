//
//  CalendarHeatmap.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Calendar component showing check-in history
struct CalendarHeatmap: View {
    let checkInDates: Set<String> // Set of date strings in YYYY-MM-DD format
    
    @State private var currentMonth = Date()
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    private let daysOfWeek = ["日", "一", "二", "三", "四", "五", "六"]
    
    private var calendar: Calendar {
        Calendar.current
    }
    
    init(checkInDates: Set<String>, weeksToShow: Int = 12) {
        self.checkInDates = checkInDates
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title and month navigation
            HStack {
                Button(action: previousMonth) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(Constants.Colors.primary)
                }
                
                Spacer()
                
                Text(monthYearString)
                    .font(.headline)
                
                Spacer()
                
                Button(action: nextMonth) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(canGoNext ? Constants.Colors.primary : Constants.Colors.textSecondary.opacity(0.3))
                }
                .disabled(!canGoNext)
            }
            
            // Stats
            HStack {
                Text("打卡日历")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                Spacer()
                
                Text("共 \(checkInDates.count) 天")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Divider()
            
            // Calendar
            VStack(spacing: 8) {
                // Days of week header
                HStack(spacing: 8) {
                    ForEach(daysOfWeek, id: \.self) { day in
                        Text(day)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(Constants.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                // Calendar grid
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                        if let date = date {
                            dayCell(for: date)
                        } else {
                            // Empty cell for padding
                            Color.clear
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
    }
    
    // MARK: - Subviews
    
    private func dayCell(for date: Date) -> some View {
        let dateString = formatDate(date)
        let hasCheckIn = checkInDates.contains(dateString)
        let isToday = calendar.isDateInToday(date)
        let isFuture = date > Date()
        let dayNumber = calendar.component(.day, from: date)
        
        return ZStack {
            // Background
            Circle()
                .fill(cellBackgroundColor(hasCheckIn: hasCheckIn, isToday: isToday, isFuture: isFuture))
            
            // Day number
            Text("\(dayNumber)")
                .font(.system(size: 14))
                .foregroundColor(textColor(hasCheckIn: hasCheckIn, isToday: isToday, isFuture: isFuture))
            
            // Check mark for check-in days
            if hasCheckIn {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Circle()
                            .fill(Constants.Colors.success)
                            .frame(width: 6, height: 6)
                            .offset(x: 4, y: 4)
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
    
    // MARK: - Helpers
    
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年 MM月"
        return formatter.string(from: currentMonth)
    }
    
    private var canGoNext: Bool {
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) else {
            return false
        }
        return nextMonth <= Date()
    }
    
    private func previousMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private func nextMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth),
           newMonth <= Date() {
            currentMonth = newMonth
        }
    }
    
    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth) else {
            return []
        }
        
        let firstDay = monthInterval.start
        let lastDay = calendar.date(byAdding: .day, value: -1, to: monthInterval.end) ?? monthInterval.start
        
        // Find the weekday of the first day (0 = Sunday, 1 = Monday, ...)
        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1
        
        // Add padding for days before the first day
        var days: [Date?] = Array(repeating: nil, count: firstWeekday)
        
        // Add all days in the month
        var currentDate = firstDay
        while currentDate <= lastDay {
            days.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }
        
        return days
    }
    
    private func cellBackgroundColor(hasCheckIn: Bool, isToday: Bool, isFuture: Bool) -> Color {
        if isFuture {
            return Constants.Colors.secondary.opacity(0.05)
        }
        
        if isToday {
            return Constants.Colors.primary.opacity(0.2)
        }
        
        if hasCheckIn {
            return Constants.Colors.primary.opacity(0.15)
        }
        
        return Color.clear
    }
    
    private func textColor(hasCheckIn: Bool, isToday: Bool, isFuture: Bool) -> Color {
        if isFuture {
            return Constants.Colors.textSecondary.opacity(0.3)
        }
        
        if isToday {
            return Constants.Colors.primary
        }
        
        if hasCheckIn {
            return Constants.Colors.primary
        }
        
        return Constants.Colors.textPrimary
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            // Example with check-ins
            CalendarHeatmap(
                checkInDates: Set([
                    "2026-01-15", "2026-01-16", "2026-01-17", "2026-01-18",
                    "2026-01-20", "2026-01-22", "2026-01-23"
                ])
            )
        }
        .padding()
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            // Example with many check-ins
            CalendarHeatmap(
                checkInDates: Set([
                    "2026-01-15", "2026-01-16", "2026-01-17", "2026-01-18",
                    "2026-01-19", "2026-01-20", "2026-01-21", "2026-01-22",
                    "2026-01-23", "2026-01-10", "2026-01-11", "2026-01-12"
                ])
            )
            
            // Example with few check-ins
            CalendarHeatmap(
                checkInDates: Set([
                    "2026-01-15", "2026-01-22", "2026-01-23"
                ])
            )
        }
        .padding()
    }
}
