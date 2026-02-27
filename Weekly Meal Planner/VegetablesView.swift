//
//  VegetablesView.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI
import SwiftData

struct VegetablesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Vegetable.name) private var vegetables: [Vegetable]
    
    @State private var newVegetable = ""
    @State private var newOrderItem = ""
    
    var orderedVegetables: [Vegetable] {
        vegetables.filter { $0.isInOrder }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Pantry header
            Text("Pantry")
                .font(.title2)
                .bold()
                .padding(.horizontal)
                .padding(.top)
            
            // Add vegetable input
            HStack {
                TextField("Add vegetable", text: $newVegetable)
                    .textFieldStyle(.roundedBorder)
                Button(action: addVegetable) {
                    Image(systemName: "plus")
                }
                .buttonStyle(.glass)
                .disabled(newVegetable.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Vegetables grid
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                    ForEach(vegetables) { veg in
                        VegetableCard(vegetable: veg, onDelete: {
                            deleteVegetable(veg)
                        })
                    }
                }
                .padding(.horizontal)
                .padding(.top, 12)
            }
            .frame(maxHeight: 200)
            
            // Order section
            Spacer().frame(height: 24)
            
            HStack {
                Text("Order")
                    .font(.title2)
                    .bold()
                Spacer()
                Button("Clear") {
                    clearOrder()
                }
                .buttonStyle(.glass)
                .disabled(orderedVegetables.isEmpty)
            }
            .padding(.horizontal)
            
            // Add to order input
            HStack(spacing: 8) {
                TextField("Add to order", text: $newOrderItem)
                    .textFieldStyle(.roundedBorder)
                Button {
                    addToOrder()
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.glass)
                .disabled(newOrderItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Order checklist
            OrderChecklistView(
                vegetables: vegetables,
                onToggle: { vegetable in
                    toggleOrder(vegetable)
                }
            )
            .padding(.horizontal)
            .padding(.top, 8)
            
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
    }
    
    private func addVegetable() {
        let trimmed = newVegetable.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        let vegetable = Vegetable(name: trimmed)
        modelContext.insert(vegetable)
        newVegetable = ""
        
        try? modelContext.save()
    }
    
    private func deleteVegetable(_ vegetable: Vegetable) {
        modelContext.delete(vegetable)
        try? modelContext.save()
    }
    
    private func addToOrder() {
        let trimmed = newOrderItem.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        // Check if vegetable already exists
        if let existing = vegetables.first(where: { $0.name.lowercased() == trimmed.lowercased() }) {
            existing.isInOrder = true
        } else {
            // Create new vegetable and add to order
            let vegetable = Vegetable(name: trimmed, isInOrder: true)
            modelContext.insert(vegetable)
        }
        
        newOrderItem = ""
        try? modelContext.save()
    }
    
    private func toggleOrder(_ vegetable: Vegetable) {
        vegetable.isInOrder.toggle()
        try? modelContext.save()
    }
    
    private func clearOrder() {
        for veg in vegetables where veg.isInOrder {
            veg.isInOrder = false
        }
        try? modelContext.save()
    }
}

struct VegetableCard: View {
    let vegetable: Vegetable
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Text(vegetable.name)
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
        .glassEffect(.regular.tint(.green.opacity(0.15)))
    }
}

struct OrderChecklistView: View {
    let vegetables: [Vegetable]
    let onToggle: (Vegetable) -> Void
    
    var body: some View {
        Group {
            if vegetables.isEmpty {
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
                GlassEffectContainer(spacing: 20) {
                    VStack(spacing: 0) {
                        ForEach(vegetables) { veg in
                            Button {
                                onToggle(veg)
                            } label: {
                                HStack {
                                    Text(veg.name)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if veg.isInOrder {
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
                            
                            if veg.id != vegetables.last?.id {
                                Divider()
                                    .padding(.leading)
                            }
                        }
                    }
                }
                .glassEffect(.regular, in: .rect(cornerRadius: 12))
            }
        }
    }
}

#Preview {
    VegetablesView()
        .modelContainer(for: Vegetable.self)
}
