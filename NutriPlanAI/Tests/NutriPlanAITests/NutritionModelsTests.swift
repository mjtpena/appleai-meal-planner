import XCTest
@testable import NutriPlanAI

final class NutritionModelsTests: XCTestCase {
    func testDayPlanDayNames() {
        let dinner = Recipe(name:"Test Dinner")
        let plan = DayPlan(dayOfWeek: 1, dinner: dinner)
        XCTAssertEqual(plan.dayName, "Monday")
        let plan7 = DayPlan(dayOfWeek: 7, dinner: dinner)
        XCTAssertEqual(plan7.dayName, "Sunday")
    }

    func testSamplePlanHas7Days() {
        let plan = MealPlanService.shared.samplePlan()
        XCTAssertEqual(plan.days.count, 7)
    }

    func testGroceryListGeneration() {
        let plan = MealPlanService.shared.samplePlan()
        let groceries = GroceryListService.generate(from: plan)
        XCTAssertNotNil(groceries)
    }
    
    func testSubscriptionTierIsPro() {
        XCTAssertFalse(SubscriptionTier.free.isPro)
        XCTAssertTrue(SubscriptionTier.monthly.isPro)
        XCTAssertTrue(SubscriptionTier.annual.isPro)
    }

    func testIngredientId() {
        let ing = Ingredient(name:"Chicken", quantity:"200", unit:"g")
        XCTAssertNotNil(ing.id)
    }
}
