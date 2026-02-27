# Weekly Meal Planner - Refactored

## 🎉 What's New

This app has been completely refactored with modern Swift best practices! Here's what changed:

### ✅ **SwiftData Migration**
- **Full persistence** for all data (vegetables, dishes, and meal plans)
- Meal plans now **persist across app launches** (finally!)
- Automatic migration from old UserDefaults-based storage
- Proper relationships between models using `@Relationship`

### 🗂️ **Modular File Structure**
The monolithic ContentView has been split into focused files:

```
📁 Weekly Meal Planner/
├── WeeklyMealPlannerApp.swift    # App entry point with SwiftData container
├── ContentView.swift              # Main TabView + migration logic
├── Models.swift                   # All SwiftData models
├── DateUtilities.swift            # Date helper functions
├── MealPlanView.swift             # Meal planning tab
├── MealCardsGrid.swift            # Meal card components
├── DishPickerSheet.swift          # Dish selection sheet
├── VegetablesView.swift           # Vegetables & order management
└── DishesView.swift               # Dishes management
```

### 🌊 **Liquid Glass Design**
The app now uses the latest Liquid Glass design language:
- Interactive glass effects on meal cards
- Glass containers for multiple elements
- Glass button styles throughout
- Tinted glass effects with meal-specific colors
- Smooth animations and transitions

### 📅 **Week-Based Planning**
- Navigate between weeks with chevron buttons
- See actual dates instead of just day names
- Week start date is tracked for each meal plan
- Plans are organized by week automatically

---

## 📦 **SwiftData Models**

### `Vegetable`
```swift
@Model
final class Vegetable {
    var name: String
    var isInOrder: Bool        // Replaces the old Set<String>
    var dateAdded: Date
}
```

### `Dish`
```swift
@Model
final class Dish {
    var name: String
    var systemImage: String?
    var assetImageName: String?
    var dateAdded: Date
}
```

### `MealPlan`
```swift
@Model
final class MealPlan {
    var dayOfWeek: String       // "Mon", "Tue", etc.
    var weekStartDate: Date     // Week identifier
    
    @Relationship(deleteRule: .cascade)
    var meals: [PlannedMeal]
}
```

### `PlannedMeal`
```swift
@Model
final class PlannedMeal {
    var mealType: String        // "Breakfast", "Lunch", "Dinner"
    var dishName: String
    var order: Int              // For maintaining dish order
    
    var mealPlan: MealPlan?    // Inverse relationship
}
```

---

## 🌟 **Key Features**

### **Meal Planning**
- ✅ Week navigation with date display
- ✅ Persistent meal plans across weeks
- ✅ Multi-dish selection per meal
- ✅ Interactive Liquid Glass cards
- ✅ Haptic feedback on interactions

### **Vegetables**
- ✅ Pantry management
- ✅ Shopping order checklist
- ✅ Add items directly to order
- ✅ Glass-styled cards
- ✅ SwiftData persistence

### **Dishes**
- ✅ Menu management
- ✅ Optional SF Symbol support
- ✅ Search in picker
- ✅ Glass-styled cards
- ✅ SwiftData persistence

---

## 🔄 **Migration from Old Version**

When you first launch the refactored app:

1. **Automatic one-time migration** runs on first launch
2. Data from UserDefaults is imported into SwiftData
3. Old data structure:
   - `persisted_vegetables_v1` → `Vegetable` models
   - `persisted_dishes_v1` → `Dish` models
   - `persisted_orderVegetables_v1` → `isInOrder` flags
4. Migration flag prevents duplicate imports
5. Your old data is preserved (not deleted)

---

## 🎨 **Liquid Glass Design Details**

### **Where It's Used**

1. **Meal Cards** (`MealCardsGrid.swift`)
   - Each card has a glass effect with tinted color
   - Interactive glass responds to touch
   - Cards are wrapped in `GlassEffectContainer`

2. **Vegetable Cards** (`VegetablesView.swift`)
   - Green-tinted glass for pantry items
   - Glass effect on order checklist container

3. **Dish Cards** (`DishesView.swift`)
   - Orange-tinted glass for menu items
   - Cards in glass container for smooth blending

4. **Buttons**
   - Week navigation chevrons use `.glassEffect(.regular.interactive(), in: .circle)`
   - Add buttons use `.buttonStyle(.glass)`
   - Clear buttons use glass style

### **Glass Effect Examples**

```swift
// Basic glass effect
.glassEffect()

// Tinted glass
.glassEffect(.regular.tint(.orange.opacity(0.1)))

// Interactive glass
.glassEffect(.regular.interactive())

// Glass with custom shape
.glassEffect(.regular.interactive(), in: .circle)

// Container for multiple glass elements
GlassEffectContainer(spacing: 20) {
    // Your glass-effect views here
}
```

---

## 🏗️ **Architecture Improvements**

### **Before**
- ❌ 500+ lines in one file
- ❌ UserDefaults for everything (no relationships)
- ❌ Meal plans lost on app restart
- ❌ String-based dictionaries (error-prone)
- ❌ Manual save/load logic scattered everywhere

### **After**
- ✅ 8 focused files (average ~150 lines)
- ✅ SwiftData with proper relationships
- ✅ Automatic persistence for everything
- ✅ Type-safe models with enums
- ✅ SwiftData handles all persistence automatically

---

## 🚀 **Future Enhancements**

Now that the foundation is solid, you can easily add:

1. **Recipe Details** - Add ingredients, instructions to dishes
2. **Smart Shopping Lists** - Auto-generate from meal plans
3. **Meal Templates** - Save and reuse favorite weekly plans
4. **Nutritional Info** - Track calories and macros
5. **Dish Photos** - Use the existing `assetImageName` property
6. **Data Export** - Share meal plans as PDF or text
7. **iCloud Sync** - SwiftData makes this trivial to add
8. **Widgets** - Show today's meals on the home screen
9. **Siri Integration** - "What's for dinner tonight?"
10. **Search & Filter** - Find meals by date range or dish type

---

## 📝 **Code Style Notes**

- Uses Swift 6 features (strict concurrency ready)
- SwiftUI best practices throughout
- Proper use of `@Query` for reactive data
- Environment model context pattern
- Type-safe enums instead of magic strings
- Clear separation of concerns
- Preview providers for all views

---

## 🔧 **Development Tips**

### **Testing the Migration**
To test migration again:
```swift
// In ContentView.swift, temporarily change:
UserDefaults.standard.set(false, forKey: "hasCompletedSwiftDataMigration")
```

### **Adding Sample Data**
In your preview providers or during development:
```swift
let container = try! ModelContainer(for: Vegetable.self, Dish.self)
let context = container.mainContext

let carrot = Vegetable(name: "Carrot")
let broccoli = Vegetable(name: "Broccoli", isInOrder: true)
context.insert(carrot)
context.insert(broccoli)

try! context.save()
```

### **Debugging Queries**
SwiftData queries are reactive. If data doesn't update:
1. Check `try? modelContext.save()` is called
2. Verify `@Query` descriptors are correct
3. Use predicates for filtering when needed

---

## 🎓 **Learning Resources**

This refactor demonstrates:
- **SwiftData** fundamentals (models, queries, relationships)
- **Liquid Glass** design implementation
- **Modular architecture** in SwiftUI
- **Type-safe modeling** with enums
- **Data migration** strategies
- **Modern SwiftUI** patterns (2026)

---

## 🧪 **Automated Testing**

The app includes a comprehensive test suite with **95+ automated tests** using Swift Testing:

### Test Coverage
- ✅ **Models Tests** - All SwiftData models, enums, and relationships
- ✅ **Date Utilities Tests** - Date calculations and formatting
- ✅ **View Logic Tests** - Business logic for all views
- ✅ **Integration Tests** - End-to-end user workflows

### Test Files
```
📁 Tests/
├── ModelsTests.swift          # 30+ tests for models & SwiftData
├── DateUtilitiesTests.swift   # 20+ tests for date functions
├── ViewLogicTests.swift       # 25+ tests for view logic
└── IntegrationTests.swift     # 20+ tests for workflows
```

### Running Tests
- **In Xcode**: Press `Cmd + U` to run all tests
- **Test Navigator**: `Cmd + 6` to view all tests
- **Individual Tests**: Click diamond icon next to test

### What's Tested
- ✅ Model initialization and persistence
- ✅ SwiftData relationships and cascade deletes
- ✅ Week navigation and date calculations
- ✅ Meal planning workflows
- ✅ Shopping list management
- ✅ Data migration from UserDefaults
- ✅ Edge cases (empty inputs, special characters)
- ✅ Performance with large datasets

See **[TEST_DOCUMENTATION.md](TEST_DOCUMENTATION.md)** for complete test documentation.

---

Enjoy your refactored, production-ready meal planning app! 🎉
