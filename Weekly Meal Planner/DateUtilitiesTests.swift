//
//  DateUtilitiesTests.swift
//  Weekly Meal Planner Tests
//
//  Created by Gautam Arjun on 27/02/26.
//

import Testing
import Foundation
@testable import Weekly_Meal_Planner

@Suite("Date Utilities Tests")
struct DateUtilitiesTests {
    
    @Suite("Start of Week Calculation")
    struct StartOfWeekTests {
        
        @Test("Start of week for current date")
        func testStartOfWeekCurrent() {
            let startOfWeek = DateUtilities.startOfWeek()
            let calendar = Calendar.current
            
            // Verify it's a Monday (weekday 2 in calendar)
            let weekday = calendar.component(.weekday, from: startOfWeek)
            #expect(weekday == 2, "Start of week should be Monday")
            
            // Verify time components are zero
            let hour = calendar.component(.hour, from: startOfWeek)
            let minute = calendar.component(.minute, from: startOfWeek)
            let second = calendar.component(.second, from: startOfWeek)
            
            #expect(hour == 0)
            #expect(minute == 0)
            #expect(second == 0)
        }
        
        @Test("Start of week for specific date - Tuesday")
        func testStartOfWeekTuesday() {
            let calendar = Calendar.current
            
            // Create a Tuesday
            var components = DateComponents()
            components.year = 2026
            components.month = 2
            components.day = 24  // This is a Tuesday
            
            guard let tuesday = calendar.date(from: components) else {
                Issue.record("Failed to create test date")
                return
            }
            
            let startOfWeek = DateUtilities.startOfWeek(for: tuesday)
            let weekday = calendar.component(.weekday, from: startOfWeek)
            
            #expect(weekday == 2, "Should return Monday even when given Tuesday")
        }
        
        @Test("Start of week for specific date - Sunday")
        func testStartOfWeekSunday() {
            let calendar = Calendar.current
            
            // Create a Sunday
            var components = DateComponents()
            components.year = 2026
            components.month = 3
            components.day = 1  // This is a Sunday
            
            guard let sunday = calendar.date(from: components) else {
                Issue.record("Failed to create test date")
                return
            }
            
            let startOfWeek = DateUtilities.startOfWeek(for: sunday)
            let weekday = calendar.component(.weekday, from: startOfWeek)
            
            #expect(weekday == 2, "Should return Monday of the same week")
        }
        
        @Test("Start of week is idempotent")
        func testStartOfWeekIdempotent() {
            let date = Date()
            let week1 = DateUtilities.startOfWeek(for: date)
            let week2 = DateUtilities.startOfWeek(for: week1)
            
            #expect(week1 == week2, "Running startOfWeek on result should return same date")
        }
    }
    
    @Suite("Date for Day of Week")
    struct DateForDayTests {
        
        @Test("Date for each day of the week")
        func testDateForEachDay() {
            let calendar = Calendar.current
            
            // Create a known Monday
            var components = DateComponents()
            components.year = 2026
            components.month = 2
            components.day = 23  // Monday
            
            guard let monday = calendar.date(from: components) else {
                Issue.record("Failed to create test date")
                return
            }
            
            let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            
            for (index, day) in daysOfWeek.enumerated() {
                let date = DateUtilities.dateForDay(day, in: monday)
                let dayComponent = calendar.component(.day, from: date)
                
                // Monday is 23rd, so each subsequent day should increment
                #expect(dayComponent == 23 + index + 1, "Day \(day) should be \(23 + index + 1)")
            }
        }
        
        @Test("Date for Monday in week")
        func testDateForMonday() {
            let calendar = Calendar.current
            
            var components = DateComponents()
            components.year = 2026
            components.month = 2
            components.day = 23  // Monday
            
            guard let weekStart = calendar.date(from: components) else {
                Issue.record("Failed to create test date")
                return
            }
            
            let mondayDate = DateUtilities.dateForDay("Mon", in: weekStart)
            let day = calendar.component(.day, from: mondayDate)
            
            #expect(day == 24)  // One day after start
        }
        
        @Test("Date for Sunday in week")
        func testDateForSunday() {
            let calendar = Calendar.current
            
            var components = DateComponents()
            components.year = 2026
            components.month = 2
            components.day = 23  // Monday
            
            guard let weekStart = calendar.date(from: components) else {
                Issue.record("Failed to create test date")
                return
            }
            
            let sundayDate = DateUtilities.dateForDay("Sun", in: weekStart)
            let day = calendar.component(.day, from: sundayDate)
            
            #expect(day == 1)  // March 1st (7 days after)
        }
        
        @Test("Date for invalid day returns week start")
        func testDateForInvalidDay() {
            let weekStart = Date()
            let invalidDate = DateUtilities.dateForDay("Invalid", in: weekStart)
            
            #expect(invalidDate == weekStart, "Invalid day should return week start")
        }
        
        @Test("All days are in correct order")
        func testAllDaysInOrder() {
            let calendar = Calendar.current
            let weekStart = DateUtilities.startOfWeek()
            let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            
            var previousDate: Date?
            
            for day in daysOfWeek {
                let date = DateUtilities.dateForDay(day, in: weekStart)
                
                if let previous = previousDate {
                    let interval = date.timeIntervalSince(previous)
                    // Should be approximately 24 hours (86400 seconds)
                    #expect(interval > 86000 && interval < 87000, "Days should be ~24 hours apart")
                }
                
                previousDate = date
            }
        }
    }
    
    @Suite("Formatted Date")
    struct FormattedDateTests {
        
        @Test("Formatted date returns string")
        func testFormattedDateReturnsString() {
            let date = Date()
            let formatted = DateUtilities.formattedDate(date)
            
            #expect(!formatted.isEmpty, "Formatted date should not be empty")
            #expect(formatted.count > 5, "Formatted date should have reasonable length")
        }
        
        @Test("Formatted date for known date")
        func testFormattedDateKnown() {
            let calendar = Calendar.current
            
            var components = DateComponents()
            components.year = 2026
            components.month = 2
            components.day = 27
            
            guard let date = calendar.date(from: components) else {
                Issue.record("Failed to create test date")
                return
            }
            
            let formatted = DateUtilities.formattedDate(date)
            
            // Should contain the year, month, and day in some form
            #expect(formatted.contains("2026") || formatted.contains("26"))
            #expect(formatted.contains("Feb") || formatted.contains("2"))
            #expect(formatted.contains("27"))
        }
        
        @Test("Formatted dates are different for different dates")
        func testFormattedDatesDifferent() {
            let calendar = Calendar.current
            let date1 = Date()
            let date2 = calendar.date(byAdding: .day, value: 1, to: date1)!
            
            let formatted1 = DateUtilities.formattedDate(date1)
            let formatted2 = DateUtilities.formattedDate(date2)
            
            #expect(formatted1 != formatted2, "Different dates should have different formatted strings")
        }
        
        @Test("Formatted date is consistent")
        func testFormattedDateConsistent() {
            let date = Date()
            let formatted1 = DateUtilities.formattedDate(date)
            let formatted2 = DateUtilities.formattedDate(date)
            
            #expect(formatted1 == formatted2, "Same date should format consistently")
        }
    }
    
    @Suite("Integration Tests")
    struct IntegrationTests {
        
        @Test("Week navigation scenario")
        func testWeekNavigationScenario() {
            let calendar = Calendar.current
            
            // Start with current week
            let thisWeek = DateUtilities.startOfWeek()
            
            // Navigate to next week
            let nextWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: thisWeek)!
            
            // Get Monday of next week
            let mondayNextWeek = DateUtilities.dateForDay("Mon", in: nextWeek)
            
            // Verify it's actually the next week
            let daysDifference = calendar.dateComponents([.day], from: thisWeek, to: mondayNextWeek).day!
            #expect(daysDifference > 6 && daysDifference < 9, "Should be about 7-8 days apart")
        }
        
        @Test("Full week iteration")
        func testFullWeekIteration() {
            let weekStart = DateUtilities.startOfWeek()
            let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            
            var dates: [Date] = []
            
            for day in daysOfWeek {
                let date = DateUtilities.dateForDay(day, in: weekStart)
                dates.append(date)
                
                let formatted = DateUtilities.formattedDate(date)
                #expect(!formatted.isEmpty)
            }
            
            #expect(dates.count == 7)
            
            // Verify all dates are unique
            let uniqueDates = Set(dates)
            #expect(uniqueDates.count == 7, "All 7 days should be unique")
        }
        
        @Test("Multiple weeks same day")
        func testMultipleWeeksSameDay() {
            let calendar = Calendar.current
            
            let week1 = DateUtilities.startOfWeek()
            let week2 = calendar.date(byAdding: .weekOfYear, value: 1, to: week1)!
            let week3 = calendar.date(byAdding: .weekOfYear, value: 2, to: week1)!
            
            let monday1 = DateUtilities.dateForDay("Mon", in: week1)
            let monday2 = DateUtilities.dateForDay("Mon", in: week2)
            let monday3 = DateUtilities.dateForDay("Mon", in: week3)
            
            // All should be Mondays
            let weekday1 = calendar.component(.weekday, from: monday1)
            let weekday2 = calendar.component(.weekday, from: monday2)
            let weekday3 = calendar.component(.weekday, from: monday3)
            
            #expect(weekday1 == 2)  // Monday
            #expect(weekday2 == 2)
            #expect(weekday3 == 2)
            
            // Should be approximately 7 days apart
            let diff1 = calendar.dateComponents([.day], from: monday1, to: monday2).day!
            let diff2 = calendar.dateComponents([.day], from: monday2, to: monday3).day!
            
            #expect(diff1 == 7)
            #expect(diff2 == 7)
        }
    }
}
