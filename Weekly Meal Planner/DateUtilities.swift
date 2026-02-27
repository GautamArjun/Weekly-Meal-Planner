//
//  DateUtilities.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import Foundation

struct DateUtilities {
    static func startOfWeek(for date: Date = Date()) -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: components) ?? date
    }
    
    static func dateForDay(_ dayOfWeek: String, in weekStartDate: Date) -> Date {
        let calendar = Calendar.current
        let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        
        guard let dayIndex = daysOfWeek.firstIndex(of: dayOfWeek) else {
            return weekStartDate
        }
        
        // Monday is considered the first day (index 0)
        // Adjust from Sunday-based calendar to Monday-based
        let adjustedDayOffset = dayIndex + 1 // Monday = day 2 in calendar (Sunday = 1)
        
        return calendar.date(byAdding: .day, value: adjustedDayOffset, to: weekStartDate) ?? weekStartDate
    }
    
    static func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
