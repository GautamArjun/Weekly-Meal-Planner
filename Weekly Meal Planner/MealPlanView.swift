//
//  MealPlanView.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI
import SwiftData

struct MealPlanView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allMealPlans: [MealPlan]
    @Query(sort: \Dish.name) private var dishes: [Dish]
    
    @State private var selectedDay: String = "Mon"
    @State private var currentWeekStart: Date
    @State private var isShowingDishPicker = false
    @State private var mealBeingEdited: MealType? = nil
    
    private let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    init() {
        _currentWeekStart = State(initialValue: DateUtilities.startOfWeek())
    }
    
    private var currentMealPlan: MealPlan? {
        allMealPlans.first { plan in
            plan.dayOfWeek == selectedDay && plan.weekStartDate == currentWeekStart
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Week navigation header
            HStack {
                Button {
                    withAnimation(.smooth) {
                        currentWeekStart = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: currentWeekStart) ?? currentWeekStart
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .glassEffect(.regular.interactive(), in: .circle)
                }
                
                Spacer()
                
                VStack(spacing: 2) {
                    Text("Week of")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(DateUtilities.formattedDate(currentWeekStart))
                        .font(.subheadline.weight(.medium))
                }
                
                Spacer()
                
                Button {
                    withAnimation(.smooth) {
                        currentWeekStart = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: currentWeekStart) ?? currentWeekStart
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .glassEffect(.regular.interactive(), in: .circle)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Day selector
            Text("Select a Day")
                .font(.title2)
                .bold()
                .padding(.horizontal)
                .padding(.top, 20)
            
            Picker("Day", selection: $selectedDay) {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day).tag(day)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Meal cards
            MealCardsGrid(
                selectedDay: selectedDay,
                mealPlan: currentMealPlan,
                onAddOrEdit: { mealType in
                    mealBeingEdited = mealType
                    isShowingDishPicker = true
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            )
            .padding(.horizontal)
            .padding(.top, 16)
            
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $isShowingDishPicker) {
            if let mealType = mealBeingEdited {
                NavigationStack {
                    DishPickerSheet(
                        mealType: mealType,
                        mealPlan: currentMealPlan,
                        selectedDay: selectedDay,
                        weekStartDate: currentWeekStart,
                        dishes: dishes,
                        onDone: {
                            isShowingDishPicker = false
                        },
                        onClear: {
                            clearMeal(mealType)
                            isShowingDishPicker = false
                        },
                        onCancel: {
                            isShowingDishPicker = false
                        }
                    )
                    .environment(\.modelContext, modelContext)
                }
                .presentationDetents([.medium, .large])
            }
        }
    }
    
    private func clearMeal(_ mealType: MealType) {
        guard let plan = currentMealPlan else { return }
        
        let mealsToRemove = plan.meals.filter { $0.mealType == mealType.rawValue }
        for meal in mealsToRemove {
            modelContext.delete(meal)
        }
        
        try? modelContext.save()
    }
}

#Preview {
    MealPlanView()
        .modelContainer(for: [MealPlan.self, PlannedMeal.self, Dish.self])
}
