# NutriPlan AI — v1.1.0 Quality Audit Report

**Date:** 2026-04-27  
**Build:** 1.1.0 (1)  
**Auditor:** Senior Apple Platform Engineer + Senior iOS/iPadOS Designer  
**Status:** ✅ All fixes implemented, all tests passing, uploaded to TestFlight

---

## Engineering Audit

### 1. ✅ Swift 6 Concurrency — `@MainActor` on ViewModels
**Status:** Fixed  
All ViewModels (`MealPlanViewModel`, `GroceryViewModel`, `OnboardingViewModel`) are decorated with `@MainActor`. The new `swapMeal` and `generate` async methods run on the main actor, ensuring UI updates are thread-safe. `tipTimer` is a `Task<Void, Never>` cancellable from the main actor.

### 2. ✅ JSON Decoding — Malformed JSON Fallback
**Status:** Fixed  
`MealPlanService` now strips GPT markdown code fences (` ```json ``` `) before decoding via `extractJSON(from:)`. All JSON decoding uses `try?` with an explicit fallback to `samplePlan()` / `sampleRecipe(mealType:)`. HTTP non-2xx responses throw `URLError(.badServerResponse)`.

### 3. ✅ Core Data — Thread Safety
**Status:** Verified OK  
`PersistenceController` uses `viewContext` with `automaticallyMergesChangesFromParent = true`. No background saves were introduced, and the app does not write to Core Data (meal plans live in memory / UserDefaults). No thread-safety issues found.

### 4. ✅ Memory — Retain Cycles
**Status:** Fixed  
`GroceryViewModel` and `MealPlanViewModel` are now owned at the `MainTabView` level as `@StateObject` / `@EnvironmentObject`, eliminating the previous bug where `GroceryView` created a separate `MealPlanViewModel` (always `nil` plan). The `tipTimer` Task is properly cancelled in `stopTipCycle()`. No closures capturing `self` strongly.

### 5. ✅ Accessibility — Macro Badges & Grocery Checkboxes
**Status:** Fixed  
- `MacroBadge` now has `.accessibilityElement(children: .ignore)` + `.accessibilityLabel("\(value) \(label)")` — e.g. "450 calories", "30g Protein".  
- Grocery items have `.accessibilityLabel` (full item text) and `.accessibilityHint` ("Unchecked. Tap to check." / "Checked. Tap to uncheck.").  
- Day selector buttons include selected state in their accessibility label.

### 6. ✅ API Key — Moved from UserDefaults to Keychain
**Status:** Fixed  
New `KeychainService.swift` using `kSecClassGenericPassword` with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. `SettingsView` loads key via `KeychainService.shared.load(forKey:)` on `.onAppear` and saves via `.onChange(of:)`. `MealPlanViewModel` reads from Keychain, never UserDefaults.

### 7. ✅ Error Handling — Network Errors with Retry
**Status:** Fixed  
`WeekPlanView` has an `.alert("Something went wrong")` that shows when `vm.error != nil`, with a **Retry** button that re-triggers generation and a **Dismiss** button. `HomeView` shows an inline orange error banner. `MealPlanService` surfaces HTTP errors as typed `URLError`.

### 8. ✅ ShareLink — Grocery Export
**Status:** Verified OK (existing format clean)  
`GroceryViewModel.exportText()` produces clean category-grouped text. `ShareLink` is now disabled when the grocery list is empty to avoid sharing an empty string.

---

## Design Audit (HIG)

### 1. ✅ Meal Card Design — Macro Badges & Spacing
**Status:** Fixed  
`RecipeCard` uses consistent 12pt internal spacing, 16pt padding. Card background changed from `Color.white` (dark-mode invisible) to `Color(.systemBackground)`. Recipe description added in `.caption` style for context.

### 2. ✅ Day Selector — Natural Scroll & Selected State
**Status:** Fixed  
Day selector pill background changed from `Color.gray.opacity(0.1)` to `Color(.secondarySystemBackground)` — adapts correctly in dark mode. Selected state remains solid `Color(hex:"2D6A4F")` with white text. Accessibility label includes "selected" for VoiceOver.

### 3. ✅ Green Palette — Light & Dark Mode
**Status:** Fixed  
- `Color.white` card backgrounds → `Color(.systemBackground)` (adapts to dark)  
- `Color.gray.opacity(0.06/0.1)` → `Color(.secondarySystemBackground)` (semantic)  
- `Color(hex:"2D6A4F")` used for accents only — works in both modes as a tinted overlay

### 4. ✅ Grocery List — Checkmark Animation
**Status:** Fixed  
Checkmark circle uses `.animation(.spring(response: 0.3))` for a satisfying snap. Strikethrough text uses `.animation(.easeInOut(duration: 0.2))`. Haptic feedback (`UIImpactFeedbackGenerator(style: .light)`) fires on every toggle.

### 5. ✅ Home View — "Today's Meals" Card
**Status:** Fixed  
When no plan exists, a visual empty state with `fork.knife.circle` SF Symbol (48pt), headline, body copy, and a prominent CTA button replaces the bare button. The card uses `Color(.secondarySystemBackground)` for proper dark mode support.

### 6. ✅ Tab Bar — Icons & Labels
**Status:** Verified OK  
Tabs: Home (`house.fill`), This Week (`calendar`), Grocery (`cart.fill`), Settings (`gear`) — appropriate SF Symbols, clear labels. Accent color `Color(hex:"2D6A4F")` set on `TabView.tint`.

### 7. ✅ Onboarding — Value & Screen Count
**Status:** Verified acceptable (3 screens: Goal → Diet → Household)  
3-step onboarding with page dots is within HIG guidelines. Each step has a single focused question. No changes needed — value proposition is clear and immediate.

### 8. ✅ Loading State — Engaging Generation Progress
**Status:** Fixed  
Replaced plain `ProgressView("Generating...")` with:
- `ProgressView()` scaled 1.5× with brand tint
- "Crafting your perfect week..." headline
- Rotating tips every 2 seconds: "Balancing your macros...", "Finding delicious recipes...", "Building your grocery list...", "Optimizing for your goals..."
- Tips animate with `.easeInOut` transition

### 9. ✅ Empty State — No Plan CTA with Illustration
**Status:** Fixed  
Both `WeekPlanView` and `HomeView` show:
- Large SF Symbol illustration (`calendar.badge.plus` / `fork.knife.circle`) at 60–64pt
- Headline + descriptive body text  
- Primary CTA button with brand color  
Used `ContentUnavailableView` pattern in `GroceryView` with an inline "Generate Plan" action button.

### 10. ✅ Meal Swap — Individual Meal Regeneration
**Status:** Implemented  
Each `RecipeCard` has a **Swap** button (`arrow.triangle.2.circlepath` icon, caption size, brand color). `MealPlanViewModel.swapMeal(dayIndex:mealType:)` calls `MealPlanService.generateSingleMeal(...)` — regenerates only that one meal via a targeted GPT prompt. Falls back to `sampleRecipe(mealType:)` on error or missing API key. Medium haptic fires on successful swap. A spinner replaces the "Regenerate" toolbar button while swapping.

---

## Summary of All Changes

| File | Change |
|------|--------|
| `Services/KeychainService.swift` | **NEW** — Secure API key storage |
| `Services/MealPlanService.swift` | JSON fence stripping, malformed-JSON fallback, `generateSingleMeal`, HTTP error handling |
| `ViewModels/MealPlanViewModel.swift` | Keychain auth, `swapMeal`, tip cycling, success/swap haptics, `isSwapping` state |
| `Views/Home/MainTabView.swift` | Hoist `MealPlanViewModel` as `@EnvironmentObject` — fixes GroceryView bug |
| `Views/Home/HomeView.swift` | `@EnvironmentObject`, semantic colors, better empty state, inline error banner |
| `Views/MealPlan/WeekPlanView.swift` | Engaging loading state, dark-mode colors, Swap button, accessibility labels, error alert, better empty state |
| `Views/Grocery/GroceryView.swift` | `@EnvironmentObject` (fixes nil plan bug), haptics, spring animations, a11y hints, ContentUnavailableView CTA |
| `Views/Settings/SettingsView.swift` | Keychain-backed API key field (was UserDefaults) |
| `project.yml` | `MARKETING_VERSION` 1.0.0 → **1.1.0**, `GENERATE_INFOPLIST_FILE: YES` for test targets |

---

## Test Results

```
✅ MealPlanViewModelTests.testInitiallyNoPlan       passed
✅ MealPlanViewModelTests.testSafeSubscript          passed
✅ MealPlanViewModelTests.testSamplePlanCanBeSet     passed
✅ NutritionModelsTests.testDayPlanDayNames          passed
✅ NutritionModelsTests.testGroceryListGeneration    passed
✅ NutritionModelsTests.testIngredientId             passed
✅ NutritionModelsTests.testSamplePlanHas7Days       passed
✅ NutritionModelsTests.testSubscriptionTierIsPro    passed
✅ NutriPlanAIUITests.testAppLaunchesWithoutCrash   passed
✅ NutriPlanAIUITests.testAppStaysRunning            passed
✅ NutriPlanAIUITests.testUIRendersContent           passed

Total: 11 tests, 0 failures
```

---

## TestFlight Upload

✅ **Build 1.1.0 (1) successfully uploaded to App Store Connect (App ID: 6763944178)**  
Processing time: ~1–2 minutes. Will appear in TestFlight shortly.
