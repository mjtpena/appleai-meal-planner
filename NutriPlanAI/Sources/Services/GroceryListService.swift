import Foundation

class GroceryListService {
    static func generate(from plan: WeekPlan) -> [GroceryCategory: [GroceryItem]] {
        var items: [String: GroceryItem] = [:]
        for day in plan.days {
            let meals = [day.breakfast, day.lunch, day.dinner].compactMap { $0 }
            for meal in meals {
                for ing in meal.ingredients {
                    let key = ing.name.lowercased()
                    if items[key] == nil {
                        let cat: GroceryCategory
                        let n = ing.name.lowercased()
                        if ["chicken","beef","salmon","tuna","shrimp","pork","turkey"].contains(where: { n.contains($0) }) { cat = .meat }
                        else if ["milk","yogurt","cheese","egg","butter","cream"].contains(where: { n.contains($0) }) { cat = .dairy }
                        else if ["rice","pasta","flour","oat","bread","quinoa","bean","lentil"].contains(where: { n.contains($0) }) { cat = .pantry }
                        else if ["frozen"].contains(where: { n.contains($0) }) { cat = .frozen }
                        else { cat = .produce }
                        items[key] = GroceryItem(name: ing.name, quantity: ing.quantity, unit: ing.unit, category: cat)
                    }
                }
            }
        }
        return Dictionary(grouping: items.values, by: \.category)
    }
}
