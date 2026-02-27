//
//  DishPickerSheet.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI
import SwiftData

struct DishPickerSheet: View {
    @Environment(\.modelContext) private var modelContext
    
    let mealType: MealType
    let mealPlan: MealPlan?
    let selectedDay: String
    let weekStartDate: Date
    let dishes: [Dish]
    let onDone: () -> Void
    let onClear: () -> Void
    let onCancel: () -> Void
    
    @State private var search: String = ""
    @State private var workingSelection: Set<String> = []
    
    var filteredDishes: [Dish] {
        search.isEmpty ? dishes : dishes.filter { dish in
            dish.name.localizedCaseInsensitiveContains(search)
        }
    }
    
    var body: some View {
        List {
            if dishes.isEmpty {
                Section {
                    VStack(spacing: 8) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 36))
                            .foregroundStyle(.secondary)
                        Text("No Dishes")
                            .font(.headline)
                        Text("Add dishes in the Dishes tab to select them here.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 24)
                    .listRowBackground(Color.clear)
                }
            } else {
                Section {
                    ForEach(filteredDishes) { dish in
                        Button {
                            toggleSelection(of: dish.name)
                        } label: {
                            DishRowLabel(dish: dish, isSelected: workingSelection.contains(dish.name))
                        }
                    }
                } header: {
                    EmptyView()
                }
            }
        }
        .onAppear {
            loadCurrentSelection()
        }
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .automatic))
        .navigationTitle(mealType.rawValue)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    onCancel()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    saveSelection()
                    onDone()
                }
            }
            ToolbarItem(placement: .bottomBar) {
                Button("Clear") {
                    workingSelection.removeAll()
                    onClear()
                }
                .disabled(workingSelection.isEmpty)
            }
        }
    }
    
    private func loadCurrentSelection() {
        guard let plan = mealPlan else {
            workingSelection = []
            return
        }
        
        let meals = plan.getMeals(for: mealType)
        workingSelection = Set(meals.map { $0.dishName })
    }
    
    private func toggleSelection(of name: String) {
        if workingSelection.contains(name) {
            workingSelection.remove(name)
        } else {
            workingSelection.insert(name)
        }
    }
    
    private func saveSelection() {
        // Get or create meal plan for this day
        let plan: MealPlan
        if let existingPlan = mealPlan {
            plan = existingPlan
        } else {
            plan = MealPlan(dayOfWeek: selectedDay, weekStartDate: weekStartDate)
            modelContext.insert(plan)
        }
        
        // Remove old meals of this type
        let oldMeals = plan.getMeals(for: mealType)
        for meal in oldMeals {
            modelContext.delete(meal)
        }
        
        // Add new meals
        for (index, dishName) in workingSelection.sorted().enumerated() {
            let newMeal = PlannedMeal(mealType: mealType.rawValue, dishName: dishName, order: index)
            newMeal.mealPlan = plan
            modelContext.insert(newMeal)
        }
        
        try? modelContext.save()
    }
}

struct DishRowLabel: View {
    let dish: Dish
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            if let systemImage = dish.systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(.secondary)
            } else if let asset = dish.assetImageName {
                Image(asset)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            Text(dish.name)
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DishPickerSheet(
            mealType: .breakfast,
            mealPlan: nil,
            selectedDay: "Mon",
            weekStartDate: Date(),
            dishes: [],
            onDone: {},
            onClear: {},
            onCancel: {}
        )
    }
    .modelContainer(for: [Dish.self, MealPlan.self])
}
