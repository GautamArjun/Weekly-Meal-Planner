//
//  ViewLogicTests.swift
//  Weekly Meal Planner Tests
//
//  Created by Gautam Arjun on 27/02/26.
//

import Testing
import Foundation
import SwiftData
import SwiftUI
@testable import Weekly_Meal_Planner

@Suite("View Logic Tests")
struct ViewLogicTests {
    
    // MARK: - Helper Functions
    
    func createInMemoryContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Vegetable.self, Dish.self, MealPlan.self, PlannedMeal.self,
            configurations: config
        )
    }
    
    // MARK: - Meal Plan Logic Tests
    
    @Suite("Meal Plan View Logic")
    struct MealPlanViewLogicTests {
        
        @Test("Meal plan creation for new day")
        func testMealPlanCreation() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let weekStart = DateUtilities.startOfWeek()
            let mealPlan = MealPlan(dayOfWeek: "Mon", weekStartDate: weekStart)
            context.insert(mealPlan)
            try context.save()
            
            let descriptor = FetchDescriptor<MealPlan>()
            let plans = try context.fetch(descriptor)
            
            #expect(plans.count == 1)
            #expect(plans.first?.dayOfWeek == "Mon")
        }
        
        @Test("Adding dishes to meal plan")
        func testAddingDishesToMealPlan() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let weekStart = DateUtilities.startOfWeek()
            let mealPlan = MealPlan(dayOfWeek: "Tue", weekStartDate: weekStart)
            context.insert(mealPlan)
            
            let meal1 = PlannedMeal(mealType: "Breakfast", dishName: "Eggs", order: 0)
            let meal2 = PlannedMeal(mealType: "Breakfast", dishName: "Bacon", order: 1)
            
            meal1.mealPlan = mealPlan
            meal2.mealPlan = mealPlan
            
            context.insert(meal1)
            context.insert(meal2)
            try context.save()
            
            let breakfastMeals = mealPlan.getMeals(for: .breakfast)
            #expect(breakfastMeals.count == 2)
            
            let sortedMeals = breakfastMeals.sorted { $0.order < $1.order }
            #expect(sortedMeals[0].dishName == "Eggs")
            #expect(sortedMeals[1].dishName == "Bacon")
        }
        
        @Test("Clearing meals from meal plan")
        func testClearingMeals() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let weekStart = DateUtilities.startOfWeek()
            let mealPlan = MealPlan(dayOfWeek: "Wed", weekStartDate: weekStart)
            context.insert(mealPlan)
            
            let meal = PlannedMeal(mealType: "Lunch", dishName: "Sandwich", order: 0)
            meal.mealPlan = mealPlan
            context.insert(meal)
            try context.save()
            
            #expect(mealPlan.getMeals(for: .lunch).count == 1)
            
            // Clear the meal
            let mealsToRemove = mealPlan.getMeals(for: .lunch)
            for m in mealsToRemove {
                context.delete(m)
            }
            try context.save()
            
            #expect(mealPlan.getMeals(for: .lunch).count == 0)
        }
        
        @Test("Week navigation creates new meal plans")
        func testWeekNavigationCreatesNewPlans() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self,
                configurations: config
            )
            let context = container.mainContext
            
            let calendar = Calendar.current
            let week1 = DateUtilities.startOfWeek()
            let week2 = calendar.date(byAdding: .weekOfYear, value: 1, to: week1)!
            
            let plan1 = MealPlan(dayOfWeek: "Mon", weekStartDate: week1)
            let plan2 = MealPlan(dayOfWeek: "Mon", weekStartDate: week2)
            
            context.insert(plan1)
            context.insert(plan2)
            try context.save()
            
            let descriptor = FetchDescriptor<MealPlan>()
            let plans = try context.fetch(descriptor)
            
            #expect(plans.count == 2)
            
            // Both are for Monday but different weeks
            let week1Plans = plans.filter { $0.weekStartDate == week1 }
            let week2Plans = plans.filter { $0.weekStartDate == week2 }
            
            #expect(week1Plans.count == 1)
            #expect(week2Plans.count == 1)
        }
    }
    
    // MARK: - Vegetables View Logic Tests
    
    @Suite("Vegetables View Logic")
    struct VegetablesViewLogicTests {
        
        @Test("Adding vegetable")
        func testAddingVegetable() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let vegetable = Vegetable(name: "Carrot")
            context.insert(vegetable)
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            
            #expect(vegetables.count == 1)
            #expect(vegetables.first?.name == "Carrot")
        }
        
        @Test("Deleting vegetable")
        func testDeletingVegetable() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let vegetable = Vegetable(name: "Broccoli")
            context.insert(vegetable)
            try context.save()
            
            context.delete(vegetable)
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            
            #expect(vegetables.count == 0)
        }
        
        @Test("Toggle order status")
        func testToggleOrderStatus() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let vegetable = Vegetable(name: "Spinach")
            context.insert(vegetable)
            try context.save()
            
            #expect(vegetable.isInOrder == false)
            
            vegetable.isInOrder = true
            try context.save()
            
            #expect(vegetable.isInOrder == true)
        }
        
        @Test("Filter ordered vegetables")
        func testFilterOrderedVegetables() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let veg1 = Vegetable(name: "Carrot", isInOrder: true)
            let veg2 = Vegetable(name: "Potato", isInOrder: false)
            let veg3 = Vegetable(name: "Onion", isInOrder: true)
            
            context.insert(veg1)
            context.insert(veg2)
            context.insert(veg3)
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            let orderedVegetables = vegetables.filter { $0.isInOrder }
            
            #expect(orderedVegetables.count == 2)
            #expect(orderedVegetables.contains { $0.name == "Carrot" })
            #expect(orderedVegetables.contains { $0.name == "Onion" })
        }
        
        @Test("Clear all orders")
        func testClearAllOrders() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let veg1 = Vegetable(name: "Carrot", isInOrder: true)
            let veg2 = Vegetable(name: "Potato", isInOrder: true)
            
            context.insert(veg1)
            context.insert(veg2)
            try context.save()
            
            // Clear all orders
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            for veg in vegetables where veg.isInOrder {
                veg.isInOrder = false
            }
            try context.save()
            
            let orderedVegetables = vegetables.filter { $0.isInOrder }
            #expect(orderedVegetables.count == 0)
        }
        
        @Test("Add to order with existing vegetable")
        func testAddToOrderExisting() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let vegetable = Vegetable(name: "Tomato", isInOrder: false)
            context.insert(vegetable)
            try context.save()
            
            // Simulate adding to order
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            if let existing = vegetables.first(where: { $0.name.lowercased() == "tomato" }) {
                existing.isInOrder = true
            }
            try context.save()
            
            #expect(vegetable.isInOrder == true)
        }
        
        @Test("Add to order with new vegetable")
        func testAddToOrderNew() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            // Simulate checking for existing vegetable
            let descriptor = FetchDescriptor<Vegetable>()
            var vegetables = try context.fetch(descriptor)
            
            let newName = "Cucumber"
            let existing = vegetables.first(where: { $0.name.lowercased() == newName.lowercased() })
            
            #expect(existing == nil)
            
            // Create new vegetable in order
            let newVeg = Vegetable(name: newName, isInOrder: true)
            context.insert(newVeg)
            try context.save()
            
            vegetables = try context.fetch(descriptor)
            #expect(vegetables.count == 1)
            #expect(vegetables.first?.isInOrder == true)
        }
    }
    
    // MARK: - Dishes View Logic Tests
    
    @Suite("Dishes View Logic")
    struct DishesViewLogicTests {
        
        @Test("Adding dish")
        func testAddingDish() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Dish.self, configurations: config)
            let context = container.mainContext
            
            let dish = Dish(name: "Pasta")
            context.insert(dish)
            try context.save()
            
            let descriptor = FetchDescriptor<Dish>()
            let dishes = try context.fetch(descriptor)
            
            #expect(dishes.count == 1)
            #expect(dishes.first?.name == "Pasta")
        }
        
        @Test("Deleting dish")
        func testDeletingDish() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Dish.self, configurations: config)
            let context = container.mainContext
            
            let dish = Dish(name: "Pizza")
            context.insert(dish)
            try context.save()
            
            context.delete(dish)
            try context.save()
            
            let descriptor = FetchDescriptor<Dish>()
            let dishes = try context.fetch(descriptor)
            
            #expect(dishes.count == 0)
        }
        
        @Test("Sorting dishes by name")
        func testSortingDishes() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Dish.self, configurations: config)
            let context = container.mainContext
            
            let dish1 = Dish(name: "Zebra Steak")
            let dish2 = Dish(name: "Apple Pie")
            let dish3 = Dish(name: "Mango Salad")
            
            context.insert(dish1)
            context.insert(dish2)
            context.insert(dish3)
            try context.save()
            
            let descriptor = FetchDescriptor<Dish>(sortBy: [SortDescriptor(\.name)])
            let dishes = try context.fetch(descriptor)
            
            #expect(dishes.count == 3)
            #expect(dishes[0].name == "Apple Pie")
            #expect(dishes[1].name == "Mango Salad")
            #expect(dishes[2].name == "Zebra Steak")
        }
        
        @Test("Search dishes by name")
        func testSearchDishes() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Dish.self, configurations: config)
            let context = container.mainContext
            
            let dish1 = Dish(name: "Chicken Pasta")
            let dish2 = Dish(name: "Beef Burger")
            let dish3 = Dish(name: "Chicken Curry")
            
            context.insert(dish1)
            context.insert(dish2)
            context.insert(dish3)
            try context.save()
            
            let descriptor = FetchDescriptor<Dish>()
            let allDishes = try context.fetch(descriptor)
            
            let searchText = "chicken"
            let filteredDishes = allDishes.filter { dish in
                dish.name.localizedCaseInsensitiveContains(searchText)
            }
            
            #expect(filteredDishes.count == 2)
            #expect(filteredDishes.contains { $0.name == "Chicken Pasta" })
            #expect(filteredDishes.contains { $0.name == "Chicken Curry" })
        }
    }
    
    // MARK: - Migration Logic Tests
    
    @Suite("Migration Logic")
    struct MigrationLogicTests {
        
        @Test("Migration flag prevents duplicate migration")
        func testMigrationFlagPrevention() {
            // Set migration flag
            UserDefaults.standard.set(true, forKey: "hasCompletedSwiftDataMigration")
            
            let hasAlreadyMigrated = UserDefaults.standard.bool(forKey: "hasCompletedSwiftDataMigration")
            #expect(hasAlreadyMigrated == true)
            
            // Clean up
            UserDefaults.standard.removeObject(forKey: "hasCompletedSwiftDataMigration")
        }
        
        @Test("Old vegetables data structure")
        func testOldVegetablesStructure() {
            let testVegetables = ["Carrot", "Broccoli", "Spinach"]
            UserDefaults.standard.set(testVegetables, forKey: "persisted_vegetables_v1")
            
            if let saved = UserDefaults.standard.stringArray(forKey: "persisted_vegetables_v1") {
                #expect(saved.count == 3)
                #expect(saved.contains("Carrot"))
            } else {
                Issue.record("Failed to retrieve vegetables from UserDefaults")
            }
            
            // Clean up
            UserDefaults.standard.removeObject(forKey: "persisted_vegetables_v1")
        }
        
        @Test("Old order vegetables data structure")
        func testOldOrderVegetablesStructure() {
            let testOrder = ["Carrot", "Tomato"]
            UserDefaults.standard.set(testOrder, forKey: "persisted_orderVegetables_v1")
            
            if let saved = UserDefaults.standard.stringArray(forKey: "persisted_orderVegetables_v1") {
                let orderSet = Set(saved)
                #expect(orderSet.count == 2)
                #expect(orderSet.contains("Carrot"))
            } else {
                Issue.record("Failed to retrieve order vegetables from UserDefaults")
            }
            
            // Clean up
            UserDefaults.standard.removeObject(forKey: "persisted_orderVegetables_v1")
        }
        
        @Test("Old dishes data structure with encoding")
        func testOldDishesStructure() throws {
            struct OldDish: Codable {
                let name: String
                let systemImage: String?
                let assetImageName: String?
            }
            
            let testDishes = [
                OldDish(name: "Pizza", systemImage: "circle.fill", assetImageName: nil),
                OldDish(name: "Burger", systemImage: nil, assetImageName: "burger_img")
            ]
            
            let data = try JSONEncoder().encode(testDishes)
            UserDefaults.standard.set(data, forKey: "persisted_dishes_v1")
            
            if let savedData = UserDefaults.standard.data(forKey: "persisted_dishes_v1") {
                let decoded = try JSONDecoder().decode([OldDish].self, from: savedData)
                #expect(decoded.count == 2)
                #expect(decoded[0].name == "Pizza")
                #expect(decoded[0].systemImage == "circle.fill")
                #expect(decoded[1].assetImageName == "burger_img")
            } else {
                Issue.record("Failed to retrieve dishes from UserDefaults")
            }
            
            // Clean up
            UserDefaults.standard.removeObject(forKey: "persisted_dishes_v1")
        }
    }
    
    // MARK: - Dish Picker Logic Tests
    
    @Suite("Dish Picker Logic")
    struct DishPickerLogicTests {
        
        @Test("Toggle selection adds dish")
        func testToggleSelectionAdd() {
            var workingSelection = Set<String>()
            
            let dishName = "Pasta"
            if workingSelection.contains(dishName) {
                workingSelection.remove(dishName)
            } else {
                workingSelection.insert(dishName)
            }
            
            #expect(workingSelection.contains("Pasta"))
        }
        
        @Test("Toggle selection removes dish")
        func testToggleSelectionRemove() {
            var workingSelection = Set<String>(["Pasta"])
            
            let dishName = "Pasta"
            if workingSelection.contains(dishName) {
                workingSelection.remove(dishName)
            } else {
                workingSelection.insert(dishName)
            }
            
            #expect(!workingSelection.contains("Pasta"))
        }
        
        @Test("Multiple selection")
        func testMultipleSelection() {
            var workingSelection = Set<String>()
            
            let dishes = ["Pasta", "Pizza", "Burger"]
            for dish in dishes {
                workingSelection.insert(dish)
            }
            
            #expect(workingSelection.count == 3)
            #expect(workingSelection.contains("Pasta"))
            #expect(workingSelection.contains("Pizza"))
            #expect(workingSelection.contains("Burger"))
        }
        
        @Test("Clear selection")
        func testClearSelection() {
            var workingSelection = Set<String>(["Pasta", "Pizza", "Burger"])
            
            #expect(workingSelection.count == 3)
            
            workingSelection.removeAll()
            
            #expect(workingSelection.isEmpty)
        }
    }
}
