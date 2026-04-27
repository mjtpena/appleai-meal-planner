import Foundation

struct OpenAIMsg: Codable { let role: String; let content: String }
struct OAIRequest: Codable {
    let model: String; let messages: [OpenAIMsg]; let maxTokens: Int; let temperature: Double
    enum CodingKeys: String, CodingKey { case model, messages; case maxTokens = "max_tokens"; case temperature }
}
struct OAIResponse: Codable { struct Choice: Codable { struct Msg: Codable { let content: String }; let message: Msg }; let choices: [Choice] }

class MealPlanService {
    static let shared = MealPlanService()
    private let apiURL = URL(string: "https://api.openai.com/v1/chat/completions")!

    // Strips markdown code fences GPT sometimes wraps around JSON
    private func extractJSON(from content: String) -> String {
        var c = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if c.hasPrefix("```json") { c = String(c.dropFirst(7)) }
        else if c.hasPrefix("```") { c = String(c.dropFirst(3)) }
        if c.hasSuffix("```") { c = String(c.dropLast(3)) }
        return c.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func generateWeeklyPlan(profile: DietaryProfile, apiKey: String) async throws -> WeekPlan {
        let prompt = """
        Create a 7-day meal plan for:
        Goal: \(profile.goal.rawValue), Diet: \(profile.dietType.rawValue),
        Cooking time: \(profile.cookingTime.rawValue), Calories/day: ~\(profile.dailyCalories)

        Return ONLY valid JSON with no markdown fences:
        {"days":[{"dayOfWeek":1,"breakfast":{"name":"...","description":"...","prepTimeMinutes":15,"macros":{"calories":350,"proteinG":20,"carbsG":45,"fatG":12},"ingredients":[{"name":"Oats","quantity":"1","unit":"cup"}],"steps":["Cook oats with water"],"mealType":"breakfast"},"lunch":{...},"dinner":{...}},...7 days]}
        Use different proteins each day. Include realistic ingredients and steps.
        """

        let req = OAIRequest(model: "gpt-4o-mini", messages: [
            OpenAIMsg(role: "system", content: "You are an expert nutritionist. Always return only raw valid JSON with no markdown, no explanation."),
            OpenAIMsg(role: "user", content: prompt)
        ], maxTokens: 3000, temperature: 0.7)

        let rawContent = try await fetchCompletion(req: req, apiKey: apiKey)
        let cleaned = extractJSON(from: rawContent)

        guard let jsonData = cleaned.data(using: .utf8) else {
            return samplePlan()
        }

        struct RawPlan: Codable {
            struct RawDay: Codable {
                let dayOfWeek: Int
                let breakfast: Recipe?
                let lunch: Recipe?
                let dinner: Recipe
            }
            let days: [RawDay]
        }

        guard let raw = try? JSONDecoder().decode(RawPlan.self, from: jsonData), !raw.days.isEmpty else {
            return samplePlan()
        }

        let days = raw.days.map { DayPlan(dayOfWeek: $0.dayOfWeek, breakfast: $0.breakfast, lunch: $0.lunch, dinner: $0.dinner) }
        return WeekPlan(days: days)
    }

    func generateSingleMeal(mealType: String, dayOfWeek: Int, profile: DietaryProfile, apiKey: String) async throws -> Recipe {
        guard !apiKey.isEmpty else { return sampleRecipe(mealType: mealType) }

        let targetCalories = profile.dailyCalories / 3
        let prompt = """
        Create a single \(mealType) recipe.
        Goal: \(profile.goal.rawValue), Diet: \(profile.dietType.rawValue),
        Cooking time: \(profile.cookingTime.rawValue), ~\(targetCalories) calories.

        Return ONLY raw valid JSON with no markdown:
        {"name":"...","description":"...","prepTimeMinutes":20,"macros":{"calories":\(targetCalories),"proteinG":30,"carbsG":45,"fatG":12},"ingredients":[{"name":"Ingredient","quantity":"1","unit":"cup"}],"steps":["Step 1"],"mealType":"\(mealType)"}
        """

        let req = OAIRequest(model: "gpt-4o-mini", messages: [
            OpenAIMsg(role: "system", content: "You are an expert nutritionist. Always return only raw valid JSON with no markdown, no explanation."),
            OpenAIMsg(role: "user", content: prompt)
        ], maxTokens: 600, temperature: 0.8)

        let rawContent = try await fetchCompletion(req: req, apiKey: apiKey)
        let cleaned = extractJSON(from: rawContent)

        guard let jsonData = cleaned.data(using: .utf8),
              let recipe = try? JSONDecoder().decode(Recipe.self, from: jsonData) else {
            return sampleRecipe(mealType: mealType)
        }
        return recipe
    }

    private func fetchCompletion(req: OAIRequest, apiKey: String) async throws -> String {
        var urlReq = URLRequest(url: apiURL)
        urlReq.httpMethod = "POST"
        urlReq.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlReq.httpBody = try JSONEncoder().encode(req)

        let (data, response) = try await URLSession.shared.data(for: urlReq)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        let oaiResponse = try JSONDecoder().decode(OAIResponse.self, from: data)
        return oaiResponse.choices.first?.message.content ?? "{}"
    }

    private func sampleRecipe(mealType: String) -> Recipe {
        switch mealType.lowercased() {
        case "breakfast":
            return Recipe(name: "Greek Yogurt Parfait", description: "Creamy yogurt with berries and granola", prepTimeMinutes: 10,
                          macros: Macros(calories: 320, proteinG: 18, carbsG: 40, fatG: 8), mealType: "breakfast")
        case "lunch":
            return Recipe(name: "Caesar Salad with Chicken", description: "Classic caesar with grilled chicken breast", prepTimeMinutes: 20,
                          macros: Macros(calories: 420, proteinG: 35, carbsG: 22, fatG: 18), mealType: "lunch")
        default:
            return Recipe(name: "Grilled Salmon with Veggies", description: "Tender salmon with seasonal roasted vegetables", prepTimeMinutes: 30,
                          macros: Macros(calories: 520, proteinG: 42, carbsG: 28, fatG: 20), mealType: "dinner")
        }
    }

    func samplePlan() -> WeekPlan {
        let dinners = ["Grilled Salmon with Veggies", "Chicken Stir Fry", "Pasta with Tomato Sauce", "Beef Tacos", "Vegetable Curry", "Grilled Chicken", "Salmon Bowl"]
        let days = dinners.enumerated().map { i, name in
            DayPlan(dayOfWeek: i + 1,
                    breakfast: Recipe(name: "Greek Yogurt Parfait", mealType: "breakfast"),
                    lunch: Recipe(name: "Caesar Salad with Chicken", mealType: "lunch"),
                    dinner: Recipe(name: name, macros: Macros(calories: 550, proteinG: 38, carbsG: 45, fatG: 18), mealType: "dinner"))
        }
        return WeekPlan(days: days)
    }
}
