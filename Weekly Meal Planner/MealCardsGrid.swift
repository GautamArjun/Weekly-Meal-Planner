//
//  MealCardsGrid.swift
//  Weekly Meal Planner
//
//  Created by Gautam Arjun on 25/05/25.
//

import SwiftUI

struct MealCardsGrid: View {
    let selectedDay: String
    let mealPlan: MealPlan?
    let onAddOrEdit: (MealType) -> Void
    
    private let meals = MealType.allCases.map { MealInfo(mealType: $0) }
    
    // Single column for full-width cards
    private var columns: [GridItem] {
        [GridItem(.flexible(), spacing: 12)]
    }
    
    var body: some View {
        GlassEffectContainer(spacing: 30) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(meals) { meal in
                    let plannedMeals = mealPlan?.getMeals(for: meal.mealType) ?? []
                    let dishNames = plannedMeals.sorted { $0.order < $1.order }.map { $0.dishName }
                    
                    let subtitle: String = {
                        if dishNames.isEmpty {
                            return "No meal planned"
                        } else if dishNames.count <= 3 {
                            return dishNames.joined(separator: ", ")
                        } else {
                            return "\(dishNames.prefix(3).joined(separator: ", ")) + \(dishNames.count - 3) more"
                        }
                    }()
                    
                    MealCard(
                        title: meal.name,
                        subtitle: subtitle,
                        icon: meal.icon,
                        tint: meal.color,
                        actionTitle: dishNames.isEmpty ? "Add" : "Edit",
                        onTap: { onAddOrEdit(meal.mealType) }
                    )
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Meals for \(selectedDay)")
    }
}

struct MealCard: View {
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
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(tint.opacity(0.1)).interactive())
        .scaleEffect(isPressed ? 0.98 : 1)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle). \(actionTitle)")
    }
}

#Preview {
    MealCardsGrid(
        selectedDay: "Mon",
        mealPlan: nil,
        onAddOrEdit: { _ in }
    )
    .padding()
}
