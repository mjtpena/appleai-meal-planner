import XCTest
@testable import NutriPlanAI

@MainActor
final class MealPlanViewModelTests: XCTestCase {
    func testInitiallyNoPlan() {
        let vm = MealPlanViewModel()
        XCTAssertNil(vm.currentPlan)
    }

    func testSamplePlanCanBeSet() {
        let vm = MealPlanViewModel()
        vm.currentPlan = MealPlanService.shared.samplePlan()
        XCTAssertNotNil(vm.currentPlan)
        XCTAssertEqual(vm.currentPlan?.days.count, 7)
    }

    func testSafeSubscript() {
        let arr = [1,2,3]
        XCTAssertEqual(arr[safe: 0], 1)
        XCTAssertNil(arr[safe: 10])
    }
}
