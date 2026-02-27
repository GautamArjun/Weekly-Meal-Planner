//
//  ContentView.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        TabView {
            MealPlanView()
                .tabItem {
                    Label("Meal Plan", systemImage: "calendar")
                }
            
            VegetablesView()
                .tabItem {
                    Label("Vegetables", systemImage: "leaf")
                }
            
            DishesView()
                .tabItem {
                    Label("Dishes", systemImage: "fork.knife")
                }
        }
        .onAppear {
            migrateFromUserDefaults()
        }
    }
    
    // MARK: - Migration from UserDefaults
    
    /// Migrates data from the old UserDefaults-based storage to SwiftData (one-time operation)
    private func migrateFromUserDefaults() {
        let hasAlreadyMigrated = UserDefaults.standard.bool(forKey: "hasCompletedSwiftDataMigration")
        guard !hasAlreadyMigrated else { return }
        
        // Migrate vegetables
        if let savedVegetables = UserDefaults.standard.stringArray(forKey: "persisted_vegetables_v1") {
            for vegName in savedVegetables {
                let vegetable = Vegetable(name: vegName)
                modelContext.insert(vegetable)
            }
        }
        
        // Migrate order vegetables
        if let savedOrderVegetables = UserDefaults.standard.stringArray(forKey: "persisted_orderVegetables_v1") {
            let orderSet = Set(savedOrderVegetables)
            
            // Fetch all vegetables and mark the ones in order
            let descriptor = FetchDescriptor<Vegetable>()
            if let vegetables = try? modelContext.fetch(descriptor) {
                for vegetable in vegetables where orderSet.contains(vegetable.name) {
                    vegetable.isInOrder = true
                }
            }
            
            // Add any order items that don't exist as vegetables yet
            let existingNames = (try? modelContext.fetch(descriptor).map { $0.name }) ?? []
            for orderName in orderSet where !existingNames.contains(orderName) {
                let vegetable = Vegetable(name: orderName, isInOrder: true)
                modelContext.insert(vegetable)
            }
        }
        
        // Migrate dishes
        if let savedDishesData = UserDefaults.standard.data(forKey: "persisted_dishes_v1") {
            struct OldDish: Codable {
                let name: String
                let systemImage: String?
                let assetImageName: String?
            }
            
            if let oldDishes = try? JSONDecoder().decode([OldDish].self, from: savedDishesData) {
                for oldDish in oldDishes {
                    let dish = Dish(
                        name: oldDish.name,
                        systemImage: oldDish.systemImage,
                        assetImageName: oldDish.assetImageName
                    )
                    modelContext.insert(dish)
                }
            }
        }
        
        // Save the migration
        try? modelContext.save()
        
        // Mark migration as complete
        UserDefaults.standard.set(true, forKey: "hasCompletedSwiftDataMigration")
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            Vegetable.self,
            Dish.self,
            MealPlan.self,
            PlannedMeal.self
        ])
}
