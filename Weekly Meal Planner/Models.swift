//
//  Models.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import Foundation
import SwiftData

// MARK: - Vegetable Model

@Model
final class Vegetable {
    var name: String
    var isInOrder: Bool
    var dateAdded: Date
    
    init(name: String, isInOrder: Bool = false) {
        self.name = name
        self.isInOrder = isInOrder
        self.dateAdded = Date()
    }
}

// MARK: - Dish Model

@Model
final class Dish {
    var name: String
    var systemImage: String?
    var assetImageName: String?
    var dateAdded: Date
    
    init(name: String, systemImage: String? = nil, assetImageName: String? = nil) {
        self.name = name
        self.systemImage = systemImage
        self.assetImageName = assetImageName
        self.dateAdded = Date()
    }
}

// MARK: - Meal Plan Model

@Model
final class MealPlan {
    var dayOfWeek: String  // "Mon", "Tue", etc.
    var weekStartDate: Date  // Start of the week this plan belongs to
    
    @Relationship(deleteRule: .cascade, inverse: \PlannedMeal.mealPlan)
    var meals: [PlannedMeal]
    
    init(dayOfWeek: String, weekStartDate: Date) {
        self.dayOfWeek = dayOfWeek
        self.weekStartDate = weekStartDate
        self.meals = []
    }
    
    func getMeals(for mealType: MealType) -> [PlannedMeal] {
        meals.filter { $0.mealType == mealType.rawValue }
    }
}

// MARK: - Planned Meal Model

@Model
final class PlannedMeal {
    var mealType: String  // "Breakfast", "Lunch", "Dinner"
    var dishName: String
    var order: Int  // For maintaining order of multiple dishes
    
    var mealPlan: MealPlan?
    
    init(mealType: String, dishName: String, order: Int = 0) {
        self.mealType = mealType
        self.dishName = dishName
        self.order = order
    }
}

// MARK: - Helper Enums

enum MealType: String, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    
    var icon: String {
        switch self {
        case .breakfast: return "sun.and.horizon.fill"
        case .lunch: return "fork.knife.circle.fill"
        case .dinner: return "moon.stars.fill"
        }
    }
    
    var color: MealColor {
        switch self {
        case .breakfast: return .yellow
        case .lunch: return .orange
        case .dinner: return .indigo
        }
    }
}

enum MealColor {
    case yellow, orange, indigo
    
    var swiftUIColor: Color {
        switch self {
        case .yellow: return .yellow
        case .orange: return .orange
        case .indigo: return .indigo
        }
    }
}

// MARK: - View Model Info

struct MealInfo: Identifiable {
    let id = UUID()
    let mealType: MealType
    
    var name: String { mealType.rawValue }
    var icon: String { mealType.icon }
    var color: Color { mealType.color.swiftUIColor }
}
