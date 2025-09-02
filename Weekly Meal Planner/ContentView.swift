//
//  ContentView.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI

struct ContentView: View {
    let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    // Persistence keys
    private let vegetablesKey = "persisted_vegetables_v1"
    private let dishesKey = "persisted_dishes_v1"
    private let orderVegetablesKey = "persisted_orderVegetables_v1"
    
    @State private var vegetables = ["Carrot", "Broccoli", "Spinach", "Tomato", "Peas", "Potato"]
    // Dish model supports images later
    @State private var dishes: [Dish] = [
        Dish(name: "Stir Fry", systemImage: "frying.pan"),
        Dish(name: "Salad", systemImage: "leaf"),
        Dish(name: "Soup", systemImage: "takeoutbag.and.cup.and.straw"),
        Dish(name: "Curry", systemImage: "flame"),
        Dish(name: "Roast", systemImage: "fork.knife")
    ]
    @State private var newVegetable = ""
    @State private var newDish = ""
    @State private var selectedDay: String = "Mon"
    
    // Store planned dishes per day and meal: ["Mon": ["Breakfast": ["Omelette", "Toast"]]]
    @State private var plannedMeals: [String: [String: [String]]] = [:]
    
    // Order list for vegetables (checklist)
    @State private var orderVegetables: Set<String> = []
    @State private var newOrderItem: String = ""
    
    // Sheet presentation for picking a dish
    @State private var isShowingDishPicker = false
    @State private var mealBeingEdited: String? = nil  // "Breakfast" | "Lunch" | "Dinner"
    
    var body: some View {
        TabView {
            // Meal Plan Tab
            VStack(alignment: .leading) {
                Text("Select a Day")
                    .font(.title2)
                    .bold()
                    .padding(.horizontal)
                    .padding(.top)

                // Segmented control day selector
                Picker("Day", selection: $selectedDay) {
                    ForEach(daysOfWeek, id: \.self) { day in
                        Text(day).tag(day)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Interactive meal cards
                MealCardsGrid(
                    selectedDay: selectedDay,
                    planned: plannedMeals[selectedDay] ?? [:],
                    onAddOrEdit: { meal in
                        mealBeingEdited = meal
                        isShowingDishPicker = true
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                )
                .padding(.horizontal)
                .padding(.top, 12)

                Spacer()
            }
            .background(Color(.systemGroupedBackground))
            .tabItem {
                Label("Meal Plan", systemImage: "calendar")
            }
            // Move the sheet here (attached to the VStack)
            .sheet(isPresented: $isShowingDishPicker) {
                NavigationStack {
                    let bindingForMeal = Binding<[String]>(
                        get: {
                            let dayPlan = plannedMeals[selectedDay] ?? [:]
                            return dayPlan[mealBeingEdited ?? ""] ?? []
                        },
                        set: { newSelection in
                            guard let meal = mealBeingEdited else { return }
                            var dayPlan = plannedMeals[selectedDay] ?? [:]
                            dayPlan[meal] = newSelection
                            plannedMeals[selectedDay] = dayPlan
                        }
                    )
                    
                    DishPickerSheet(
                        title: mealBeingEdited ?? "Select Dishes",
                        dishes: $dishes,
                        selectedDishes: bindingForMeal,
                        onDone: {
                            isShowingDishPicker = false
                        },
                        onClear: {
                            guard let meal = mealBeingEdited else { return }
                            var dayPlan = plannedMeals[selectedDay] ?? [:]
                            dayPlan[meal] = []
                            plannedMeals[selectedDay] = dayPlan
                            isShowingDishPicker = false
                        },
                        onCancel: {
                            isShowingDishPicker = false
                        }
                    )
                }
                .presentationDetents([.medium, .large])
            }
            
            // Vegetables Tab
            VStack(alignment: .leading) {
                // Pantry header
                Text("Pantry")
                    .font(.title2)
                    .bold()
                    .padding(.horizontal)
                    .padding(.top)
                
                Section {
                    HStack {
                        TextField("Add vegetable", text: $newVegetable)
                            .textFieldStyle(.roundedBorder)
                        Button(action: {
                            let trimmed = newVegetable.trimmingCharacters(in: .whitespaces)
                            guard !trimmed.isEmpty else { return }
                            vegetables.append(trimmed)
                            newVegetable = ""
                        }) {
                            Image(systemName: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.horizontal)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                        ForEach(vegetables, id: \.self) { veg in
                            HStack {
                                Text(veg)
                                Spacer()
                                Button(role: .destructive) {
                                    if let idx = vegetables.firstIndex(of: veg) {
                                        vegetables.remove(at: idx)
                                        // Also remove from order list if it existed
                                        orderVegetables.remove(veg)
                                    }
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity)
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Extra spacing between sections
                Spacer().frame(height: 16)
                
                // Order header styled like "Pantry"
                HStack {
                    Text("Order")
                        .font(.title2)
                        .bold()
                    Spacer()
                    Button("Clear") {
                        orderVegetables.removeAll()
                    }
                    .disabled(orderVegetables.isEmpty)
                }
                .padding(.horizontal)
                
                // Add-to-Order input
                HStack(spacing: 8) {
                    TextField("Add to order", text: $newOrderItem)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        let trimmed = newOrderItem.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        orderVegetables.insert(trimmed)
                        newOrderItem = ""
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(newOrderItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal)
                .padding(.top, 4)
                
                // Order content
                Group {
                    let combinedItems: [String] = {
                        // Items in Pantry first, then any ordered items not already in Pantry
                        let extras = orderVegetables.subtracting(vegetables)
                        return (vegetables + extras.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending })
                    }()
                    
                    if combinedItems.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "cart")
                                .font(.system(size: 32))
                                .foregroundStyle(.secondary)
                            Text("No vegetables available to order.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    } else {
                        // Lightweight checklist
                        VStack(spacing: 0) {
                            ForEach(combinedItems, id: \.self) { veg in
                                Button {
                                    toggleOrder(for: veg)
                                } label: {
                                    HStack {
                                        Text(veg)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        if orderVegetables.contains(veg) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(.tint)
                                        } else {
                                            Image(systemName: "circle")
                                                .foregroundStyle(.tertiary)
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.vertical, 10)
                                }
                                .buttonStyle(.plain)
                                Divider()
                                    .padding(.leading)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.secondarySystemBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Color(.separator), lineWidth: 0.5)
                        )
                        .padding(.horizontal)
                        .padding(.top, 6)
                    }
                }
                
                Spacer()
            }
            .tabItem {
                Label("Vegetables", systemImage: "leaf")
            }
            
            // Possible Dishes Tab
            VStack(alignment: .leading) {
                // Updated heading style to match "Select a Day"
                Text("Menu")
                    .font(.title2)
                    .bold()
                    .padding(.horizontal)
                    .padding(.top)
                
                Section {
                    HStack {
                        TextField("Add dish", text: $newDish)
                            .textFieldStyle(.roundedBorder)
                        Button(action: {
                            let trimmed = newDish.trimmingCharacters(in: .whitespaces)
                            guard !trimmed.isEmpty else { return }
                            // For now we create a Dish with just a name; you can attach an image later
                            dishes.append(Dish(name: trimmed))
                            newDish = ""
                        }) {
                            Image(systemName: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.horizontal)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                        ForEach(dishes) { dish in
                            HStack {
                                if let systemImage = dish.systemImage {
                                    Image(systemName: systemImage)
                                        .foregroundStyle(.secondary)
                                }
                                Text(dish.name)
                                Spacer()
                                Button(role: .destructive) {
                                    if let idx = dishes.firstIndex(where: { $0.id == dish.id }) {
                                        dishes.remove(at: idx)
                                    }
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                }
                Spacer()
            }
            .tabItem {
                Label("Dishes", systemImage: "fork.knife")
            }
        }
        .onAppear {
            loadVegetables()
            loadDishes()
            loadOrderVegetables()
            // Clean up order list if it contains items not in current vegetables
            orderVegetables = orderVegetables.intersection(vegetables).union(orderVegetables.subtracting(vegetables))
        }
        .onChange(of: vegetables) {
            saveVegetables()
            // Keep order list in sync with available vegetables (but keep extras the user added)
            let extras = orderVegetables.subtracting(vegetables)
            orderVegetables = orderVegetables.intersection(vegetables).union(extras)
            saveOrderVegetables()
        }
        .onChange(of: dishes) {
            saveDishes()
        }
        .onChange(of: orderVegetables) {
            saveOrderVegetables()
        }
    }
    
    // MARK: - Actions
    
    private func toggleOrder(for veg: String) {
        if orderVegetables.contains(veg) {
            orderVegetables.remove(veg)
        } else {
            orderVegetables.insert(veg)
        }
    }
    
    // MARK: - Persistence
    
    private func saveVegetables() {
        UserDefaults.standard.set(vegetables, forKey: vegetablesKey)
    }
    
    private func loadVegetables() {
        if let saved = UserDefaults.standard.stringArray(forKey: vegetablesKey), !saved.isEmpty {
            vegetables = saved
        }
    }
    
    private func saveDishes() {
        do {
            let data = try JSONEncoder().encode(dishes)
            UserDefaults.standard.set(data, forKey: dishesKey)
        } catch {
            print("Failed to encode dishes: \(error)")
        }
    }
    
    private func loadDishes() {
        guard let data = UserDefaults.standard.data(forKey: dishesKey) else { return }
        do {
            let decoded = try JSONDecoder().decode([Dish].self, from: data)
            if !decoded.isEmpty {
                dishes = decoded
            }
        } catch {
            print("Failed to decode dishes: \(error)")
        }
    }
    
    private func saveOrderVegetables() {
        let array = Array(orderVegetables)
        UserDefaults.standard.set(array, forKey: orderVegetablesKey)
    }
    private func loadOrderVegetables() {
        if let saved = UserDefaults.standard.stringArray(forKey: orderVegetablesKey) {
            orderVegetables = Set(saved)
        }
    }
}

// MARK: - MealCardsGrid

private struct MealCardsGrid: View {
    let selectedDay: String
    // Now maps meal name -> array of dish names
    let planned: [String: [String]]
    let onAddOrEdit: (String) -> Void
    
    private let meals: [MealInfo] = [
        MealInfo(name: "Breakfast", icon: "sun.and.horizon.fill", color: .yellow),
        MealInfo(name: "Lunch", icon: "fork.knife.circle.fill", color: .orange),
        MealInfo(name: "Dinner", icon: "moon.stars.fill", color: .indigo)
    ]
    
    // Single column for full-width cards
    private var columns: [GridItem] {
        [GridItem(.flexible(), spacing: 12)]
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(meals) { meal in
                let selections = planned[meal.name] ?? []
                let subtitle: String = {
                    if selections.isEmpty {
                        return "No meal planned"
                    } else if selections.count <= 3 {
                        return selections.joined(separator: ", ")
                    } else {
                        return "\(selections.prefix(3).joined(separator: ", ")) + \(selections.count - 3) more"
                    }
                }()
                
                MealCard(
                    title: meal.name,
                    subtitle: subtitle,
                    icon: meal.icon,
                    tint: meal.color,
                    actionTitle: selections.isEmpty ? "Add" : "Edit",
                    onTap: { onAddOrEdit(meal.name) }
                )
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Meals for \(selectedDay)")
    }
}

private struct MealCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let actionTitle: String
    let onTap: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(tint)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .layoutPriority(1)
                
                Spacer(minLength: 8)
                
                Text(actionTitle)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(tint.opacity(0.15))
                    .foregroundColor(tint)
                    .clipShape(Capsule())
                    .fixedSize()
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 0.5)
            )
            .scaleEffect(isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle). \(actionTitle)")
    }
}

private struct MealInfo: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
}

// MARK: - Dish model

private struct Dish: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    // Optional image support for later
    var systemImage: String? = nil      // Use an SF Symbol name
    var assetImageName: String? = nil   // Or use an asset catalog image
    
    init(id: UUID = UUID(), name: String, systemImage: String? = nil, assetImageName: String? = nil) {
        self.id = id
        self.name = name
        self.systemImage = systemImage
        self.assetImageName = assetImageName
    }
}

// MARK: - DishPickerSheet (Multi-select)

private struct DishPickerSheet: View {
    let title: String
    @Binding var dishes: [Dish]
    // Binding to the selected dishes for the target meal
    @Binding var selectedDishes: [String]
    let onDone: () -> Void
    let onClear: () -> Void
    let onCancel: () -> Void
    
    @State private var search: String = ""
    // Local working copy so user can cancel without committing changes
    @State private var workingSelection: Set<String> = []
    
    var filteredDishes: [Dish] {
        return search.isEmpty ? dishes : dishes.filter { dish in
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
            workingSelection = Set(selectedDishes)
        }
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .automatic))
        .navigationTitle(String(title))
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    onCancel()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    selectedDishes = Array(workingSelection)
                    onDone()
                }
            }
            ToolbarItem(placement: .bottomBar) {
                Button("Clear") {
                    workingSelection.removeAll()
                    selectedDishes = []
                    onClear()
                }
                .disabled(selectedDishes.isEmpty && workingSelection.isEmpty)
            }
        }
    }
    
    private func toggleSelection(of name: String) {
        if workingSelection.contains(name) {
            workingSelection.remove(name)
        } else {
            workingSelection.insert(name)
        }
    }
}

private struct DishRowLabel: View {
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
    ContentView()
}
