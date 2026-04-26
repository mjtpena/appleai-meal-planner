import Foundation

enum NutritionGoal: String, CaseIterable, Codable {
    case loseWeight = "Lose weight"
    case maintain = "Maintain weight"
    case buildMuscle = "Build muscle"
    case eatHealthier = "Eat healthier"
}

enum DietType: String, CaseIterable, Codable {
    case none = "No restrictions"
    case vegetarian = "Vegetarian"
    case vegan = "Vegan"
    case keto = "Keto"
    case paleo = "Paleo"
    case glutenFree = "Gluten-Free"
}

enum CookingTime: String, CaseIterable, Codable {
    case quick = "Quick (under 20 min)"
    case easy = "Easy (20–40 min)"
    case anyTime = "I love cooking"
}

struct Macros: Codable {
    let calories: Int
    let proteinG: Double
    let carbsG: Double
    let fatG: Double
}

struct Ingredient: Codable, Identifiable {
    let id: UUID
    let name: String
    let quantity: String
    let unit: String
    
    init(name: String, quantity: String, unit: String) {
        self.id = UUID()
        self.name = name
        self.quantity = quantity
        self.unit = unit
    }
    
    enum CodingKeys: String, CodingKey {
        case name, quantity, unit
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.name = try c.decode(String.self, forKey: .name)
        self.quantity = try c.decode(String.self, forKey: .quantity)
        self.unit = try c.decode(String.self, forKey: .unit)
    }
    
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(quantity, forKey: .quantity)
        try c.encode(unit, forKey: .unit)
    }
}

struct Recipe: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String
    let prepTimeMinutes: Int
    let macros: Macros
    let ingredients: [Ingredient]
    let steps: [String]
    let mealType: String
    var isFavorited: Bool = false

    init(name: String, description: String = "", prepTimeMinutes: Int = 30,
         macros: Macros = Macros(calories: 400, proteinG: 30, carbsG: 40, fatG: 15),
         ingredients: [Ingredient] = [], steps: [String] = [], mealType: String = "dinner") {
        self.id = UUID()
        self.name = name
        self.description = description
        self.prepTimeMinutes = prepTimeMinutes
        self.macros = macros
        self.ingredients = ingredients
        self.steps = steps
        self.mealType = mealType
    }
    
    enum CodingKeys: String, CodingKey {
        case name, description, prepTimeMinutes, macros, ingredients, steps, mealType
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.name = try c.decode(String.self, forKey: .name)
        self.description = try c.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.prepTimeMinutes = try c.decodeIfPresent(Int.self, forKey: .prepTimeMinutes) ?? 30
        self.macros = try c.decodeIfPresent(Macros.self, forKey: .macros) ?? Macros(calories: 400, proteinG: 30, carbsG: 40, fatG: 15)
        self.ingredients = try c.decodeIfPresent([Ingredient].self, forKey: .ingredients) ?? []
        self.steps = try c.decodeIfPresent([String].self, forKey: .steps) ?? []
        self.mealType = try c.decodeIfPresent(String.self, forKey: .mealType) ?? "dinner"
        self.isFavorited = false
    }
    
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(description, forKey: .description)
        try c.encode(prepTimeMinutes, forKey: .prepTimeMinutes)
        try c.encode(macros, forKey: .macros)
        try c.encode(ingredients, forKey: .ingredients)
        try c.encode(steps, forKey: .steps)
        try c.encode(mealType, forKey: .mealType)
    }
}

struct DayPlan: Identifiable, Codable {
    let id: UUID
    let dayOfWeek: Int
    var breakfast: Recipe?
    var lunch: Recipe?
    var dinner: Recipe
    
    init(dayOfWeek: Int, breakfast: Recipe? = nil, lunch: Recipe? = nil, dinner: Recipe) {
        self.id = UUID()
        self.dayOfWeek = dayOfWeek
        self.breakfast = breakfast
        self.lunch = lunch
        self.dinner = dinner
    }
    
    enum CodingKeys: String, CodingKey {
        case dayOfWeek, breakfast, lunch, dinner
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.dayOfWeek = try c.decode(Int.self, forKey: .dayOfWeek)
        self.breakfast = try c.decodeIfPresent(Recipe.self, forKey: .breakfast)
        self.lunch = try c.decodeIfPresent(Recipe.self, forKey: .lunch)
        self.dinner = try c.decode(Recipe.self, forKey: .dinner)
    }
    
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(dayOfWeek, forKey: .dayOfWeek)
        try c.encodeIfPresent(breakfast, forKey: .breakfast)
        try c.encodeIfPresent(lunch, forKey: .lunch)
        try c.encode(dinner, forKey: .dinner)
    }
    
    var dayName: String {
        let days = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"]
        return days[(dayOfWeek - 1) % 7]
    }
}

struct WeekPlan: Identifiable, Codable {
    let id: UUID
    var days: [DayPlan]
    let generatedAt: Date
    
    init(days: [DayPlan]) {
        self.id = UUID()
        self.days = days
        self.generatedAt = Date()
    }
    
    enum CodingKeys: String, CodingKey {
        case days, generatedAt
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.days = try c.decode([DayPlan].self, forKey: .days)
        self.generatedAt = try c.decodeIfPresent(Date.self, forKey: .generatedAt) ?? Date()
    }
    
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(days, forKey: .days)
        try c.encode(generatedAt, forKey: .generatedAt)
    }
}

struct DietaryProfile: Codable {
    var goal: NutritionGoal = .eatHealthier
    var dietType: DietType = .none
    var cookingTime: CookingTime = .easy
    var householdSize: Int = 2
    var dailyCalories: Int = 2000
}

enum SubscriptionTier: String { case free, monthly, annual; var isPro: Bool { self != .free } }
