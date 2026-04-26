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

    func generateWeeklyPlan(profile: DietaryProfile, apiKey: String) async throws -> WeekPlan {
        let prompt = """
        Create a 7-day meal plan for:
        Goal: \(profile.goal.rawValue), Diet: \(profile.dietType.rawValue),
        Cooking time: \(profile.cookingTime.rawValue), Calories/day: ~\(profile.dailyCalories)
        
        Return ONLY valid JSON:
        {"days":[{"dayOfWeek":1,"breakfast":{"name":"...","description":"...","prepTimeMinutes":15,"macros":{"calories":350,"proteinG":20,"carbsG":45,"fatG":12},"ingredients":[{"name":"Oats","quantity":"1","unit":"cup"}],"steps":["Cook oats with water"],"mealType":"breakfast"},"lunch":{...},"dinner":{...}},...7 days]}
        Use different proteins each day. Include realistic ingredients and steps.
        """

        let req = OAIRequest(model: "gpt-4o-mini", messages: [
            OpenAIMsg(role: "system", content: "You are an expert nutritionist. Always return only valid JSON, no explanations."),
            OpenAIMsg(role: "user", content: prompt)
        ], maxTokens: 3000, temperature: 0.7)

        var urlReq = URLRequest(url: apiURL)
        urlReq.httpMethod = "POST"
        urlReq.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlReq.httpBody = try JSONEncoder().encode(req)

        let (data, _) = try await URLSession.shared.data(for: urlReq)
        let response = try JSONDecoder().decode(OAIResponse.self, from: data)
        let content = response.choices.first?.message.content ?? "{}"

        guard let jsonData = content.data(using: .utf8) else { throw URLError(.cannotParseResponse) }

        struct RawPlan: Codable {
            struct RawDay: Codable {
                let dayOfWeek: Int
                let breakfast: Recipe?
                let lunch: Recipe?
                let dinner: Recipe
            }
            let days: [RawDay]
        }

        let raw = try JSONDecoder().decode(RawPlan.self, from: jsonData)
        let days = raw.days.map { DayPlan(dayOfWeek: $0.dayOfWeek, breakfast: $0.breakfast, lunch: $0.lunch, dinner: $0.dinner) }
        return WeekPlan(days: days)
    }

    func samplePlan() -> WeekPlan {
        let dinners = ["Grilled Salmon with Veggies","Chicken Stir Fry","Pasta with Tomato Sauce","Beef Tacos","Vegetable Curry","Grilled Chicken","Salmon Bowl"]
        let days = dinners.enumerated().map { i, name in
            DayPlan(dayOfWeek: i+1,
                breakfast: Recipe(name: "Greek Yogurt Parfait", mealType: "breakfast"),
                lunch: Recipe(name: "Caesar Salad with Chicken", mealType: "lunch"),
                dinner: Recipe(name: name, macros: Macros(calories: 550, proteinG: 38, carbsG: 45, fatG: 18), mealType: "dinner"))
        }
        return WeekPlan(days: days)
    }
}
