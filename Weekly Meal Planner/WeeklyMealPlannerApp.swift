//
//  WeeklyMealPlannerApp.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI
import SwiftData

@main
struct WeeklyMealPlannerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Vegetable.self,
            Dish.self,
            MealPlan.self,
            PlannedMeal.self
        ])
    }
}
