import SwiftUI

struct GroceryView: View {
    @StateObject private var vm = GroceryViewModel()
    @StateObject private var planVM = MealPlanViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.groceries.isEmpty {
                    ContentUnavailableView("No grocery list yet", systemImage: "cart",
                        description: Text("Generate a meal plan first to create your grocery list."))
                } else {
                    List {
                        ForEach(GroceryCategory.allCases, id:\.self) { cat in
                            if let items = vm.groceries[cat], !items.isEmpty {
                                Section(cat.rawValue) {
                                    ForEach(items) { item in
                                        HStack {
                                            Image(systemName: vm.checkedItems.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                                .foregroundStyle(vm.checkedItems.contains(item.id) ? Color(hex:"2D6A4F") : .secondary)
                                            Text("\(item.quantity) \(item.unit) \(item.name)")
                                                .strikethrough(vm.checkedItems.contains(item.id))
                                                .foregroundStyle(vm.checkedItems.contains(item.id) ? .secondary : .primary)
                                        }
                                        .contentShape(Rectangle())
                                        .onTapGesture { vm.toggle(item) }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Grocery List")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: vm.exportText()) { Image(systemName: "square.and.arrow.up") }
                }
            }
        }
        .onAppear {
            if let plan = planVM.currentPlan { vm.loadGroceries(from: plan) }
        }
    }
}
