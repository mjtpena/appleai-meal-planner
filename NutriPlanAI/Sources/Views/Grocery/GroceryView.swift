import SwiftUI

struct GroceryView: View {
    @EnvironmentObject private var vm: MealPlanViewModel
    @StateObject private var groceryVM = GroceryViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if groceryVM.groceries.isEmpty {
                    ContentUnavailableView {
                        Label("No grocery list yet", systemImage: "cart")
                    } description: {
                        Text("Generate a meal plan first to automatically build your grocery list.")
                    } actions: {
                        Button("Generate Plan") {
                            Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(hex: "2D6A4F"))
                    }
                } else {
                    List {
                        ForEach(GroceryCategory.allCases, id: \.self) { cat in
                            if let items = groceryVM.groceries[cat], !items.isEmpty {
                                Section(cat.rawValue) {
                                    ForEach(items) { item in
                                        HStack {
                                            Image(systemName: groceryVM.checkedItems.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                                .foregroundStyle(groceryVM.checkedItems.contains(item.id) ? Color(hex: "2D6A4F") : .secondary)
                                                .animation(.spring(response: 0.3), value: groceryVM.checkedItems.contains(item.id))
                                            Text("\(item.quantity) \(item.unit) \(item.name)")
                                                .strikethrough(groceryVM.checkedItems.contains(item.id))
                                                .foregroundStyle(groceryVM.checkedItems.contains(item.id) ? .secondary : .primary)
                                                .animation(.easeInOut(duration: 0.2), value: groceryVM.checkedItems.contains(item.id))
                                        }
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            groceryVM.toggle(item)
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }
                                        .accessibilityLabel("\(item.quantity) \(item.unit) \(item.name)")
                                        .accessibilityHint(groceryVM.checkedItems.contains(item.id) ? "Checked. Tap to uncheck." : "Unchecked. Tap to check.")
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
                    ShareLink(item: groceryVM.exportText()) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(groceryVM.groceries.isEmpty)
                }
            }
        }
        .onAppear {
            if let plan = vm.currentPlan { groceryVM.loadGroceries(from: plan) }
        }
        .onChange(of: vm.currentPlan?.id) { _, _ in
            if let plan = vm.currentPlan { groceryVM.loadGroceries(from: plan) }
        }
    }
}
