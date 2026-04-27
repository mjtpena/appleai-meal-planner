import Foundation
import UIKit

@MainActor
class MealPlanViewModel: ObservableObject {
    @Published var currentPlan: WeekPlan?
    @Published var isGenerating = false
    @Published var isSwapping = false
    @Published var error: String?
    @Published var selectedDayIndex = 0
    @Published var tipIndex = 0

    let generationTips = [
        "Balancing your macros...",
        "Finding delicious recipes...",
        "Building your grocery list...",
        "Optimizing for your goals..."
    ]

    private var tipTimer: Task<Void, Never>?

    func generate(profile: DietaryProfile) async {
        isGenerating = true
        error = nil
        startTipCycle()
        let apiKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""
        do {
            if apiKey.isEmpty {
                currentPlan = MealPlanService.shared.samplePlan()
            } else {
                currentPlan = try await MealPlanService.shared.generateWeeklyPlan(profile: profile, apiKey: apiKey)
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            self.error = error.localizedDescription
            currentPlan = MealPlanService.shared.samplePlan()
        }
        stopTipCycle()
        isGenerating = false
    }

    func swapMeal(dayIndex: Int, mealType: String) async {
        guard var plan = currentPlan, plan.days.indices.contains(dayIndex) else { return }
        isSwapping = true
        error = nil
        let apiKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""
        let profile = OnboardingViewModel.loadProfile()
        do {
            let newRecipe = try await MealPlanService.shared.generateSingleMeal(
                mealType: mealType,
                dayOfWeek: plan.days[dayIndex].dayOfWeek,
                profile: profile,
                apiKey: apiKey
            )
            switch mealType.lowercased() {
            case "breakfast": plan.days[dayIndex].breakfast = newRecipe
            case "lunch": plan.days[dayIndex].lunch = newRecipe
            default: plan.days[dayIndex].dinner = newRecipe
            }
            currentPlan = plan
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        } catch {
            self.error = error.localizedDescription
        }
        isSwapping = false
    }

    private func startTipCycle() {
        tipTimer?.cancel()
        tipTimer = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled else { break }
                tipIndex = (tipIndex + 1) % generationTips.count
            }
        }
    }

    private func stopTipCycle() {
        tipTimer?.cancel()
        tipTimer = nil
    }

    var selectedDay: DayPlan? { currentPlan?.days[safe: selectedDayIndex] }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
