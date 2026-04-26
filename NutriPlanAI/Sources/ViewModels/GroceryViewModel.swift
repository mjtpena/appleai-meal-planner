import Foundation

@MainActor
class GroceryViewModel: ObservableObject {
    @Published var groceries: [GroceryCategory: [GroceryItem]] = [:]
    @Published var checkedItems: Set<UUID> = []

    func loadGroceries(from plan: WeekPlan) {
        groceries = GroceryListService.generate(from: plan)
    }

    func toggle(_ item: GroceryItem) {
        if checkedItems.contains(item.id) { checkedItems.remove(item.id) }
        else { checkedItems.insert(item.id) }
    }

    func exportText() -> String {
        groceries.flatMap { cat, items in
            [cat.rawValue] + items.map { "  □ \($0.quantity) \($0.unit) \($0.name)" }
        }.joined(separator: "\n")
    }
}
