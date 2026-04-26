import Foundation

@MainActor
class MealPlanViewModel: ObservableObject {
    @Published var currentPlan: WeekPlan?
    @Published var isGenerating = false
    @Published var error: String?
    @Published var selectedDayIndex = 0

    func generate(profile: DietaryProfile) async {
        isGenerating = true; error = nil
        let apiKey = UserDefaults.standard.string(forKey: "openAIKey") ?? ""
        do {
            if apiKey.isEmpty {
                currentPlan = MealPlanService.shared.samplePlan()
            } else {
                currentPlan = try await MealPlanService.shared.generateWeeklyPlan(profile: profile, apiKey: apiKey)
            }
        } catch {
            self.error = error.localizedDescription
            currentPlan = MealPlanService.shared.samplePlan()
        }
        isGenerating = false
    }

    var selectedDay: DayPlan? { currentPlan?.days[safe: selectedDayIndex] }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
