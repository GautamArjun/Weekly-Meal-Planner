//
//  DishesView.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI
import SwiftData

struct DishesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Dish.name) private var dishes: [Dish]
    
    @State private var newDish = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Menu header
            Text("Menu")
                .font(.title2)
                .bold()
                .padding(.horizontal)
                .padding(.top)
            
            // Add dish input
            HStack {
                TextField("Add dish", text: $newDish)
                    .textFieldStyle(.roundedBorder)
                Button(action: addDish) {
                    Image(systemName: "plus")
                }
                .buttonStyle(.glass)
                .disabled(newDish.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Dishes grid
            ScrollView {
                GlassEffectContainer(spacing: 20) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                        ForEach(dishes) { dish in
                            DishCard(dish: dish, onDelete: {
                                deleteDish(dish)
                            })
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 12)
            }
            
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
    }
    
    private func addDish() {
        let trimmed = newDish.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        let dish = Dish(name: trimmed)
        modelContext.insert(dish)
        newDish = ""
        
        try? modelContext.save()
    }
    
    private func deleteDish(_ dish: Dish) {
        modelContext.delete(dish)
        try? modelContext.save()
    }
}

struct DishCard: View {
    let dish: Dish
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Text(dish.name)
                .lineLimit(1)
            Spacer()
            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .glassEffect(.regular.tint(.orange.opacity(0.1)))
    }
}

#Preview {
    DishesView()
        .modelContainer(for: Dish.self)
}
