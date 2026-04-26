import Foundation

struct GroceryItem: Identifiable {
    let id = UUID()
    let name: String
    let quantity: String
    let unit: String
    var isChecked: Bool = false
    let category: GroceryCategory
}

enum GroceryCategory: String, CaseIterable {
    case produce = "🥬 Produce"
    case meat = "🥩 Meat & Fish"
    case dairy = "🧀 Dairy & Eggs"
    case pantry = "🫙 Pantry"
    case frozen = "❄️ Frozen"
    case other = "🛒 Other"
}
