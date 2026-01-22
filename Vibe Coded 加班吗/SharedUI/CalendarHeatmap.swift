//
//  CalendarHeatmap.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Calendar heatmap component showing check-in history
struct CalendarHeatmap: View {
    let checkInDates: Set<String> // Set of date strings in YYYY-MM-DD format
    let startDate: Date
    let endDate: Date
    
    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let daysOfWeek = ["日", "一", "二", "三", "四", "五", "六"]
    
    init(checkInDates: Set<String>, weeksToShow: Int = 12) {
        self.checkInDates = checkInDates
        
        // Calculate date range
        let calendar = Calendar.current
        self.endDate = Date()
        self.startDate = calendar.date(byAdding: .weekOfYear, value: -weeksToShow, to: endDate) ?? endDate
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            HStack {
                Text("打卡日历")
                    .font(.headline)
                
                Spacer()
                
                Text("\(checkInDates.count) 天")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            // Calendar Grid
            VStack(spacing: 8) {
                // Days of week header
                HStack(spacing: 4) {
                    ForEach(daysOfWeek, id: \.self) { day in
                        Text(day)
                            .font(.caption2)
                            .foregroundColor(Constants.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                // Calendar grid
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(dateRange, id: \.self) { date in
                        dayCell(for: date)
                    }
                }
            }
            
            // Legend
            legend
        }
        .padding()
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
    }
    
    // MARK: - Subviews
    
    private func dayCell(for date: Date) -> some View {
        let dateString = formatDate(date)
        let hasCheckIn = checkInDates.contains(dateString)
        let isFuture = date > Date()
        let isToday = Calendar.current.isDateInToday(date)
        
        return RoundedRectangle(cornerRadius: 3)
            .fill(cellColor(hasCheckIn: hasCheckIn, isFuture: isFuture, isToday: isToday))
            .aspectRatio(1, contentMode: .fit)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .stroke(isToday ? Constants.Colors.primary : Color.clear, lineWidth: 2)
            )
    }
    
    private var legend: some View {
        HStack(spacing: 16) {
            Text("更少")
                .font(.caption2)
                .foregroundColor(Constants.Colors.textSecondary)
            
            HStack(spacing: 4) {
                ForEach(0..<5) { level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(legendColor(level: level))
                        .frame(width: 12, height: 12)
                }
            }
            
            Text("更多")
                .font(.caption2)
                .foregroundColor(Constants.Colors.textSecondary)
        }
    }
    
    // MARK: - Helpers
    
    private var dateRange: [Date] {
        var dates: [Date] = []
        let calendar = Calendar.current
        
        // Start from the beginning of the week containing startDate
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: startDate)) else {
            return []
        }
        
        var currentDate = weekStart
        
        // Generate dates until we pass endDate
        while currentDate <= endDate {
            dates.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }
        
        // Pad to complete the last week
        let remainder = dates.count % 7
        if remainder != 0 {
            for _ in 0..<(7 - remainder) {
                if let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) {
                    dates.append(nextDate)
                    currentDate = nextDate
                }
            }
        }
        
        return dates
    }
    
    private func cellColor(hasCheckIn: Bool, isFuture: Bool, isToday: Bool) -> Color {
        if isFuture {
            return Constants.Colors.secondary.opacity(0.05)
        }
        
        if hasCheckIn {
            return Constants.Colors.primary.opacity(0.8)
        }
        
        return Constants.Colors.secondary.opacity(0.1)
    }
    
    private func legendColor(level: Int) -> Color {
        switch level {
        case 0:
            return Constants.Colors.secondary.opacity(0.1)
        case 1:
            return Constants.Colors.primary.opacity(0.3)
        case 2:
            return Constants.Colors.primary.opacity(0.5)
        case 3:
            return Constants.Colors.primary.opacity(0.7)
        default:
            return Constants.Colors.primary.opacity(0.9)
        }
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
