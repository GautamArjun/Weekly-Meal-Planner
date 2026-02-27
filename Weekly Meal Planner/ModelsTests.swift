//
//  ModelsTests.swift
//  Weekly Meal Planner Tests
//
//  Created by Gautam Arjun on 27/02/26.
//

import Testing
import Foundation
import SwiftData
@testable import Weekly_Meal_Planner

@Suite("Model Tests")
struct ModelsTests {
    
    // MARK: - Vegetable Model Tests
    
    @Suite("Vegetable Model")
    struct VegetableTests {
        
        @Test("Vegetable initialization with default values")
        func testVegetableInitialization() {
            let vegetable = Vegetable(name: "Carrot")
            
            #expect(vegetable.name == "Carrot")
            #expect(vegetable.isInOrder == false)
            #expect(vegetable.dateAdded.timeIntervalSinceNow < 1) // Within 1 second
        }
        
        @Test("Vegetable initialization with order flag")
        func testVegetableInitializationWithOrder() {
            let vegetable = Vegetable(name: "Broccoli", isInOrder: true)
            
            #expect(vegetable.name == "Broccoli")
            #expect(vegetable.isInOrder == true)
        }
        
        @Test("Vegetable order toggle")
        func testVegetableOrderToggle() {
            let vegetable = Vegetable(name: "Spinach")
            
            #expect(vegetable.isInOrder == false)
            
            vegetable.isInOrder = true
            #expect(vegetable.isInOrder == true)
            
            vegetable.isInOrder = false
            #expect(vegetable.isInOrder == false)
        }
    }
    
    // MARK: - Dish Model Tests
    
    @Suite("Dish Model")
    struct DishTests {
        
        @Test("Dish initialization with name only")
        func testDishInitializationBasic() {
            let dish = Dish(name: "Pasta")
            
            #expect(dish.name == "Pasta")
            #expect(dish.systemImage == nil)
            #expect(dish.assetImageName == nil)
            #expect(dish.dateAdded.timeIntervalSinceNow < 1)
        }
        
        @Test("Dish initialization with system image")
        func testDishInitializationWithSystemImage() {
            let dish = Dish(name: "Salad", systemImage: "leaf.fill")
            
            #expect(dish.name == "Salad")
            #expect(dish.systemImage == "leaf.fill")
            #expect(dish.assetImageName == nil)
        }
        
        @Test("Dish initialization with asset image")
        func testDishInitializationWithAssetImage() {
            let dish = Dish(name: "Pizza", assetImageName: "pizza_image")
            
            #expect(dish.name == "Pizza")
            #expect(dish.systemImage == nil)
            #expect(dish.assetImageName == "pizza_image")
        }
        
        @Test("Dish initialization with both images")
        func testDishInitializationWithBothImages() {
            let dish = Dish(
                name: "Burger",
                systemImage: "fork.knife",
                assetImageName: "burger_image"
            )
            
            #expect(dish.name == "Burger")
            #expect(dish.systemImage == "fork.knife")
            #expect(dish.assetImageName == "burger_image")
        }
    }
    
    // MARK: - MealPlan Model Tests
    
    @Suite("MealPlan Model")
    struct MealPlanTests {
        
        @Test("MealPlan initialization")
        func testMealPlanInitialization() {
            let weekStart = Date()
            let mealPlan = MealPlan(dayOfWeek: "Mon", weekStartDate: weekStart)
            
            #expect(mealPlan.dayOfWeek == "Mon")
            #expect(mealPlan.weekStartDate == weekStart)
            #expect(mealPlan.meals.isEmpty)
        }
        
        @Test("MealPlan get meals by type - empty")
        func testGetMealsByTypeEmpty() {
            let mealPlan = MealPlan(dayOfWeek: "Tue", weekStartDate: Date())
            
            let breakfastMeals = mealPlan.getMeals(for: .breakfast)
            #expect(breakfastMeals.isEmpty)
        }
        
        @Test("MealPlan get meals by type - with data")
        func testGetMealsByTypeWithData() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let mealPlan = MealPlan(dayOfWeek: "Wed", weekStartDate: Date())
            context.insert(mealPlan)
            
            let breakfast1 = PlannedMeal(mealType: "Breakfast", dishName: "Eggs", order: 0)
            let breakfast2 = PlannedMeal(mealType: "Breakfast", dishName: "Toast", order: 1)
            let lunch = PlannedMeal(mealType: "Lunch", dishName: "Salad", order: 0)
            
            breakfast1.mealPlan = mealPlan
            breakfast2.mealPlan = mealPlan
            lunch.mealPlan = mealPlan
            
            context.insert(breakfast1)
            context.insert(breakfast2)
            context.insert(lunch)
            
            try context.save()
            
            let breakfastMeals = mealPlan.getMeals(for: .breakfast)
            let lunchMeals = mealPlan.getMeals(for: .lunch)
            let dinnerMeals = mealPlan.getMeals(for: .dinner)
            
            #expect(breakfastMeals.count == 2)
            #expect(lunchMeals.count == 1)
            #expect(dinnerMeals.count == 0)
            
            #expect(breakfastMeals.contains { $0.dishName == "Eggs" })
            #expect(breakfastMeals.contains { $0.dishName == "Toast" })
            #expect(lunchMeals.first?.dishName == "Salad")
        }
    }
    
    // MARK: - PlannedMeal Model Tests
    
    @Suite("PlannedMeal Model")
    struct PlannedMealTests {
        
        @Test("PlannedMeal initialization")
        func testPlannedMealInitialization() {
            let meal = PlannedMeal(mealType: "Dinner", dishName: "Steak")
            
            #expect(meal.mealType == "Dinner")
            #expect(meal.dishName == "Steak")
            #expect(meal.order == 0)
            #expect(meal.mealPlan == nil)
        }
        
        @Test("PlannedMeal initialization with order")
        func testPlannedMealInitializationWithOrder() {
            let meal = PlannedMeal(mealType: "Breakfast", dishName: "Pancakes", order: 3)
            
            #expect(meal.mealType == "Breakfast")
            #expect(meal.dishName == "Pancakes")
            #expect(meal.order == 3)
        }
        
        @Test("PlannedMeal relationship to MealPlan")
        func testPlannedMealRelationship() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let mealPlan = MealPlan(dayOfWeek: "Thu", weekStartDate: Date())
            context.insert(mealPlan)
            
            let meal = PlannedMeal(mealType: "Lunch", dishName: "Soup", order: 0)
            meal.mealPlan = mealPlan
            context.insert(meal)
            
            try context.save()
            
            #expect(meal.mealPlan === mealPlan)
            #expect(mealPlan.meals.contains { $0.dishName == "Soup" })
        }
    }
    
    // MARK: - MealType Enum Tests
    
    @Suite("MealType Enum")
    struct MealTypeTests {
        
        @Test("MealType raw values")
        func testMealTypeRawValues() {
            #expect(MealType.breakfast.rawValue == "Breakfast")
            #expect(MealType.lunch.rawValue == "Lunch")
            #expect(MealType.dinner.rawValue == "Dinner")
        }
        
        @Test("MealType icons")
        func testMealTypeIcons() {
            #expect(MealType.breakfast.icon == "sun.and.horizon.fill")
            #expect(MealType.lunch.icon == "fork.knife.circle.fill")
            #expect(MealType.dinner.icon == "moon.stars.fill")
        }
        
        @Test("MealType colors")
        func testMealTypeColors() {
            #expect(MealType.breakfast.color == .yellow)
            #expect(MealType.lunch.color == .orange)
            #expect(MealType.dinner.color == .indigo)
        }
        
        @Test("MealType all cases")
        func testMealTypeAllCases() {
            let allCases = MealType.allCases
            
            #expect(allCases.count == 3)
            #expect(allCases.contains(.breakfast))
            #expect(allCases.contains(.lunch))
            #expect(allCases.contains(.dinner))
        }
    }
    
    // MARK: - MealColor Enum Tests
    
    @Suite("MealColor Enum")
    struct MealColorTests {
        
        @Test("MealColor SwiftUI color conversion")
        func testMealColorConversion() {
            #expect(MealColor.yellow.swiftUIColor == .yellow)
            #expect(MealColor.orange.swiftUIColor == .orange)
            #expect(MealColor.indigo.swiftUIColor == .indigo)
        }
    }
    
    // MARK: - MealInfo Tests
    
    @Suite("MealInfo Struct")
    struct MealInfoTests {
        
        @Test("MealInfo initialization from MealType")
        func testMealInfoInitialization() {
            let info = MealInfo(mealType: .breakfast)
            
            #expect(info.name == "Breakfast")
            #expect(info.icon == "sun.and.horizon.fill")
            #expect(info.color == .yellow)
        }
        
        @Test("MealInfo has unique IDs")
        func testMealInfoUniqueIDs() {
            let info1 = MealInfo(mealType: .breakfast)
            let info2 = MealInfo(mealType: .breakfast)
            
            #expect(info1.id != info2.id)
        }
    }
    
    // MARK: - SwiftData Integration Tests
    
    @Suite("SwiftData Integration")
    struct SwiftDataIntegrationTests {
        
        @Test("ModelContainer initialization")
        func testModelContainerInitialization() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: Vegetable.self, Dish.self, MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            
            #expect(container.mainContext != nil)
        }
        
        @Test("Vegetable persistence")
        func testVegetablePersistence() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Vegetable.self, configurations: config)
            let context = container.mainContext
            
            let vegetable = Vegetable(name: "Tomato", isInOrder: true)
            context.insert(vegetable)
            try context.save()
            
            let descriptor = FetchDescriptor<Vegetable>()
            let vegetables = try context.fetch(descriptor)
            
            #expect(vegetables.count == 1)
            #expect(vegetables.first?.name == "Tomato")
            #expect(vegetables.first?.isInOrder == true)
        }
        
        @Test("Dish persistence")
        func testDishPersistence() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Dish.self, configurations: config)
            let context = container.mainContext
            
            let dish1 = Dish(name: "Pizza", systemImage: "circle.fill")
            let dish2 = Dish(name: "Burger")
            
            context.insert(dish1)
            context.insert(dish2)
            try context.save()
            
            let descriptor = FetchDescriptor<Dish>(sortBy: [SortDescriptor(\.name)])
            let dishes = try context.fetch(descriptor)
            
            #expect(dishes.count == 2)
            #expect(dishes[0].name == "Burger")
            #expect(dishes[1].name == "Pizza")
            #expect(dishes[1].systemImage == "circle.fill")
        }
        
        @Test("MealPlan cascade delete")
        func testMealPlanCascadeDelete() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: MealPlan.self, PlannedMeal.self,
                configurations: config
            )
            let context = container.mainContext
            
            let mealPlan = MealPlan(dayOfWeek: "Fri", weekStartDate: Date())
            context.insert(mealPlan)
            
            let meal1 = PlannedMeal(mealType: "Breakfast", dishName: "Cereal", order: 0)
            let meal2 = PlannedMeal(mealType: "Lunch", dishName: "Sandwich", order: 0)
            
            meal1.mealPlan = mealPlan
            meal2.mealPlan = mealPlan
            
            context.insert(meal1)
            context.insert(meal2)
            try context.save()
            
            // Verify meals exist
            let mealDescriptor = FetchDescriptor<PlannedMeal>()
            var meals = try context.fetch(mealDescriptor)
            #expect(meals.count == 2)
            
            // Delete meal plan
            context.delete(mealPlan)
            try context.save()
            
            // Verify cascade delete
            meals = try context.fetch(mealDescriptor)
            #expect(meals.count == 0)
        }
        
        @Test("Multiple MealPlans for different weeks")
        func testMultipleWeekMealPlans() throws {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: MealPlan.self, configurations: config)
            let context = container.mainContext
            
            let week1 = Date()
            let week2 = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: week1)!
            
            let plan1 = MealPlan(dayOfWeek: "Mon", weekStartDate: week1)
            let plan2 = MealPlan(dayOfWeek: "Mon", weekStartDate: week2)
            let plan3 = MealPlan(dayOfWeek: "Tue", weekStartDate: week1)
            
            context.insert(plan1)
            context.insert(plan2)
            context.insert(plan3)
            try context.save()
            
            let descriptor = FetchDescriptor<MealPlan>()
            let plans = try context.fetch(descriptor)
            
            #expect(plans.count == 3)
            
            // Filter by week
            let week1Plans = plans.filter { $0.weekStartDate == week1 }
            #expect(week1Plans.count == 2)
        }
    }
}
