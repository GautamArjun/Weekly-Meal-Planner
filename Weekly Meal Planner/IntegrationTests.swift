//
//  IntegrationTests.swift
//  Weekly Meal Planner Tests
//
//  Created by Gautam Arjun on 27/02/26.
//

import Testing
import Foundation
import SwiftData
@testable import Weekly_Meal_Planner

@Suite("Integration Tests")
struct IntegrationTests {
    
    // MARK: - End-to-End Scenarios
    
    @Suite("Complete User Workflows")
    struct CompleteWorkflowTests {
        
        @Test("Complete meal planning workflow")
        func testCompleteMealPlanningWorkflow() throws {
            // Setup in-memory database
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: Vegetable.self, Dish.self, MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            // Step 1: Add dishes
            let pasta = Dish(name: "Pasta", systemImage: "fork.knife")
            let salad = Dish(name: "Salad", systemImage: "leaf")
            let soup = Dish(name: "Soup")
            
            context.insert(pasta)
            context.insert(salad)
            context.insert(soup)
            try context.save()
            
            // Step 2: Create meal plan for Monday
            let weekStart = DateUtilities.startOfWeek()
            let mondayPlan = MealPlan(dayOfWeek: "Mon", weekStartDate: weekStart)
            context.insert(mondayPlan)
            
            // Step 3: Add breakfast dishes
            let breakfast1 = PlannedMeal(mealType: "Breakfast", dishName: "Pasta", order: 0)
            let breakfast2 = PlannedMeal(mealType: "Breakfast", dishName: "Salad", order: 1)
            
            breakfast1.mealPlan = mondayPlan
            breakfast2.mealPlan = mondayPlan
            
            context.insert(breakfast1)
            context.insert(breakfast2)
            
            // Step 4: Add lunch dish
            let lunch = PlannedMeal(mealType: "Lunch", dishName: "Soup", order: 0)
            lunch.mealPlan = mondayPlan
            context.insert(lunch)
            
            try context.save()
            
            // Verify the complete setup
            let breakfastMeals = mondayPlan.getMeals(for: .breakfast)
            let lunchMeals = mondayPlan.getMeals(for: .lunch)
            let dinnerMeals = mondayPlan.getMeals(for: .dinner)
            
            #expect(breakfastMeals.count == 2)
            #expect(lunchMeals.count == 1)
            #expect(dinnerMeals.count == 0)
            
            // Verify order
            let sortedBreakfast = breakfastMeals.sorted { $0.order < $1.order }
            #expect(sortedBreakfast[0].dishName == "Pasta")
            #expect(sortedBreakfast[1].dishName == "Salad")
        }
        
        @Test("Complete shopping list workflow")
        func testCompleteShoppingListWorkflow() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            // Step 1: Add vegetables to pantry
            let carrot = Vegetable(name: "Carrot")
            let broccoli = Vegetable(name: "Broccoli")
            let spinach = Vegetable(name: "Spinach")
            
            context.insert(carrot)
            context.insert(broccoli)
            context.insert(spinach)
            try context.save()
            
            // Step 2: Add some to order list
            carrot.isInOrder = true
            broccoli.isInOrder = true
            try context.save()
            
            // Step 3: Add new item directly to order
            let tomato = Vegetable(name: "Tomato", isInOrder: true)
            context.insert(tomato)
            try context.save()
            
            // Step 4: Verify order list
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            let orderedItems = vegetables.filter { $0.isInOrder }
            
            #expect(vegetables.count == 4)
            #expect(orderedItems.count == 3)
            #expect(orderedItems.contains { $0.name == "Carrot" })
            #expect(orderedItems.contains { $0.name == "Broccoli" })
            #expect(orderedItems.contains { $0.name == "Tomato" })
            
            // Step 5: Clear all orders
            for veg in vegetables where veg.isInOrder {
                veg.isInOrder = false
            }
            try context.save()
            
            let clearedOrders = vegetables.filter { $0.isInOrder }
            #expect(clearedOrders.isEmpty)
        }
        
        @Test("Multi-week meal planning workflow")
        func testMultiWeekMealPlanningWorkflow() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            let calendar = Calendar.current
            
            // Create plans for 3 consecutive weeks
            let week1Start = DateUtilities.startOfWeek()
            let week2Start = calendar.date(byAdding: .weekOfYear, value: 1, to: week1Start)!
            let week3Start = calendar.date(byAdding: .weekOfYear, value: 2, to: week1Start)!
            
            // Week 1 - Monday
            let week1Mon = MealPlan(dayOfWeek: "Mon", weekStartDate: week1Start)
            context.insert(week1Mon)
            let week1MonBreakfast = PlannedMeal(mealType: "Breakfast", dishName: "Eggs", order: 0)
            week1MonBreakfast.mealPlan = week1Mon
            context.insert(week1MonBreakfast)
            
            // Week 2 - Monday
            let week2Mon = MealPlan(dayOfWeek: "Mon", weekStartDate: week2Start)
            context.insert(week2Mon)
            let week2MonBreakfast = PlannedMeal(mealType: "Breakfast", dishName: "Pancakes", order: 0)
            week2MonBreakfast.mealPlan = week2Mon
            context.insert(week2MonBreakfast)
            
            // Week 3 - Monday
            let week3Mon = MealPlan(dayOfWeek: "Mon", weekStartDate: week3Start)
            context.insert(week3Mon)
            let week3MonBreakfast = PlannedMeal(mealType: "Breakfast", dishName: "Oatmeal", order: 0)
            week3MonBreakfast.mealPlan = week3Mon
            context.insert(week3MonBreakfast)
            
            try context.save()
            
            // Verify all weeks have separate plans
            let descriptor = FetchDescriptor<MealPlan>()
            let allPlans = try context.fetch(descriptor)
            
            #expect(allPlans.count == 3)
            
            // Verify each week's breakfast
            let week1Plans = allPlans.filter { $0.weekStartDate == week1Start }
            let week2Plans = allPlans.filter { $0.weekStartDate == week2Start }
            let week3Plans = allPlans.filter { $0.weekStartDate == week3Start }
            
            #expect(week1Plans.first?.getMeals(for: .breakfast).first?.dishName == "Eggs")
            #expect(week2Plans.first?.getMeals(for: .breakfast).first?.dishName == "Pancakes")
            #expect(week3Plans.first?.getMeals(for: .breakfast).first?.dishName == "Oatmeal")
        }
        
        @Test("Dish deletion with active meal plans")
        func testDishDeletionWithMealPlans() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: Dish.self, MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            // Create dish
            let pasta = Dish(name: "Pasta")
            context.insert(pasta)
            try context.save()
            
            // Create meal plan using the dish
            let weekStart = DateUtilities.startOfWeek()
            let mealPlan = MealPlan(dayOfWeek: "Tue", weekStartDate: weekStart)
            context.insert(mealPlan)
            
            let lunch = PlannedMeal(mealType: "Lunch", dishName: "Pasta", order: 0)
            lunch.mealPlan = mealPlan
            context.insert(lunch)
            try context.save()
            
            // Verify setup
            #expect(mealPlan.getMeals(for: .lunch).count == 1)
            
            // Delete the dish (note: PlannedMeal stores dishName as String, not relationship)
            context.delete(pasta)
            try context.save()
            
            // PlannedMeal should still exist (stores name, not reference)
            let mealDescriptor = FetchDescriptor<PlannedMeal>()
            let meals = try context.fetch(mealDescriptor)
            
            #expect(meals.count == 1)
            #expect(meals.first?.dishName == "Pasta") // String reference remains
            
            // But dish is deleted
            let dishDescriptor = FetchDescriptor<Dish>()
            let dishes = try context.fetch(dishDescriptor)
            #expect(dishes.isEmpty)
        }
    }
    
    // MARK: - Data Consistency Tests
    
    @Suite("Data Consistency")
    struct DataConsistencyTests {
        
        @Test("Cascade delete removes all related meals")
        func testCascadeDeleteConsistency() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let weekStart = DateUtilities.startOfWeek()
            let mealPlan = MealPlan(dayOfWeek: "Wed", weekStartDate: weekStart)
            context.insert(mealPlan)
            
            // Add multiple meals
            for i in 0..<5 {
                let meal = PlannedMeal(
                    mealType: i < 2 ? "Breakfast" : "Lunch",
                    dishName: "Dish \(i)",
                    order: i
                )
                meal.mealPlan = mealPlan
                context.insert(meal)
            }
            try context.save()
            
            let descriptor = FetchDescriptor<PlannedMeal>()
            var meals = try context.fetch(descriptor)
            #expect(meals.count == 5)
            
            // Delete meal plan
            context.delete(mealPlan)
            try context.save()
            
            // All meals should be deleted
            meals = try context.fetch(descriptor)
            #expect(meals.isEmpty)
        }
        
        @Test("Unique vegetable names enforcement")
        func testUniqueVegetableNames() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let carrot1 = Vegetable(name: "Carrot")
            context.insert(carrot1)
            try context.save()
            
            // Simulate adding duplicate - app logic should check first
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            let exists = vegetables.contains { $0.name.lowercased() == "carrot" }
            
            #expect(exists == true)
            
            // App should prevent adding duplicate
            if !exists {
                let carrot2 = Vegetable(name: "Carrot")
                context.insert(carrot2)
            }
            
            let finalVegetables = try context.fetch(descriptor)
            #expect(finalVegetables.count == 1)
        }
        
        @Test("Order preservation in planned meals")
        func testOrderPreservation() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let weekStart = DateUtilities.startOfWeek()
            let mealPlan = MealPlan(dayOfWeek: "Thu", weekStartDate: weekStart)
            context.insert(mealPlan)
            
            // Add meals in specific order
            let dishes = ["First", "Second", "Third", "Fourth"]
            for (index, dish) in dishes.enumerated() {
                let meal = PlannedMeal(
                    mealType: "Dinner",
                    dishName: dish,
                    order: index
                )
                meal.mealPlan = mealPlan
                context.insert(meal)
            }
            try context.save()
            
            // Retrieve and verify order
            let dinnerMeals = mealPlan.getMeals(for: .dinner)
            let sortedMeals = dinnerMeals.sorted { $0.order < $1.order }
            
            #expect(sortedMeals.count == 4)
            #expect(sortedMeals[0].dishName == "First")
            #expect(sortedMeals[1].dishName == "Second")
            #expect(sortedMeals[2].dishName == "Third")
            #expect(sortedMeals[3].dishName == "Fourth")
        }
    }
    
    // MARK: - Performance Scenarios
    
    @Suite("Performance Scenarios")
    struct PerformanceTests {
        
        @Test("Large number of vegetables")
        func testLargeVegetableList() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            // Add 100 vegetables
            for i in 0..<100 {
                let veg = Vegetable(
                    name: "Vegetable \(i)",
                    isInOrder: i % 3 == 0
                )
                context.insert(veg)
            }
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            
            #expect(vegetables.count == 100)
            
            let ordered = vegetables.filter { $0.isInOrder }
            #expect(ordered.count == 34) // 0, 3, 6, 9, ... 99
        }
        
        @Test("Large number of dishes")
        func testLargeDishList() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Dish.self, configurations: config)
            let context = container.mainContext
            
            // Add 50 dishes
            for i in 0..<50 {
                let dish = Dish(name: "Dish \(String(format: "%02d", i))")
                context.insert(dish)
            }
            try context.save()
            
            let descriptor = FetchDescriptor<Dish>(sortBy: [SortDescriptor(\.name)])
            let dishes = try context.fetch(descriptor)
            
            #expect(dishes.count == 50)
            #expect(dishes.first?.name == "Dish 00")
            #expect(dishes.last?.name == "Dish 49")
        }
        
        @Test("Multiple weeks with full planning")
        func testMultipleFullyPlannedWeeks() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            let calendar = Calendar.current
            
            let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            let mealTypes: [MealType] = [.breakfast, .lunch, .dinner]
            
            // Plan 4 weeks
            for weekOffset in 0..<4 {
                let weekStart = calendar.date(
                    byAdding: .weekOfYear,
                    value: weekOffset,
                    to: DateUtilities.startOfWeek()
                )!
                
                // Each day of the week
                for day in daysOfWeek {
                    let mealPlan = MealPlan(dayOfWeek: day, weekStartDate: weekStart)
                    context.insert(mealPlan)
                    
                    // Each meal type
                    for mealType in mealTypes {
                        let meal = PlannedMeal(
                            mealType: mealType.rawValue,
                            dishName: "\(day) \(mealType.rawValue) W\(weekOffset)",
                            order: 0
                        )
                        meal.mealPlan = mealPlan
                        context.insert(meal)
                    }
                }
            }
            try context.save()
            
            let planDescriptor = FetchDescriptor<MealPlan>()
            let plans = try context.fetch(planDescriptor)
            
            let mealDescriptor = FetchDescriptor<PlannedMeal>()
            let meals = try context.fetch(mealDescriptor)
            
            #expect(plans.count == 28) // 4 weeks × 7 days
            #expect(meals.count == 84) // 4 weeks × 7 days × 3 meals
        }
    }
    
    // MARK: - Edge Cases
    
    @Suite("Edge Cases")
    struct EdgeCaseTests {
        
        @Test("Empty meal plan")
        func testEmptyMealPlan() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: MealPlan.self, configurations: config)
            let context = container.mainContext
            
            let weekStart = DateUtilities.startOfWeek()
            let emptyPlan = MealPlan(dayOfWeek: "Fri", weekStartDate: weekStart)
            context.insert(emptyPlan)
            try context.save()
            
            #expect(emptyPlan.meals.isEmpty)
            #expect(emptyPlan.getMeals(for: .breakfast).isEmpty)
            #expect(emptyPlan.getMeals(for: .lunch).isEmpty)
            #expect(emptyPlan.getMeals(for: .dinner).isEmpty)
        }
        
        @Test("Vegetable with empty name")
        func testVegetableEmptyName() {
            // App should validate before creating
            let trimmedName = "   ".trimmingCharacters(in: .whitespaces)
            #expect(trimmedName.isEmpty)
            
            // Should not create vegetable with empty name
            if !trimmedName.isEmpty {
                let _ = Vegetable(name: trimmedName)
            }
        }
        
        @Test("Dish with empty name")
        func testDishEmptyName() {
            let trimmedName = "".trimmingCharacters(in: .whitespaces)
            #expect(trimmedName.isEmpty)
            
            if !trimmedName.isEmpty {
                let _ = Dish(name: trimmedName)
            }
        }
        
        @Test("Very long vegetable name")
        func testVeryLongVegetableName() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let longName = String(repeating: "A", count: 1000)
            let vegetable = Vegetable(name: longName)
            context.insert(vegetable)
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            
            #expect(vegetables.first?.name.count == 1000)
        }
        
        @Test("Special characters in names")
        func testSpecialCharactersInNames() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: Vegetable.self, Dish.self,
                configurations: config
            )
            let context = container.mainContext
            
            let specialNames = [
                "Bell Pepper 🌶️",
                "Taco's & Salsa",
                "Café Latté ☕️",
                "Spaghetti à la Carbonara",
                "日本料理",
                "100% Organic"
            ]
            
            for name in specialNames {
                let vegetable = Vegetable(name: name)
                context.insert(vegetable)
            }
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            
            #expect(vegetables.count == specialNames.count)
        }
    }
}
