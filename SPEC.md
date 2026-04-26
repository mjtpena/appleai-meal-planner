# NutriPlan AI — Complete Build Specification

## 1. Executive Summary

**App Name:** NutriPlan AI  
**Tagline:** "Your personal AI nutritionist and weekly meal planner"  
**Platform:** iOS 16+  
**Language:** Swift / SwiftUI  
**Category:** Health & Fitness  
**Target Release:** 4–5 weeks from start  

### Profit Thesis
The AI-driven meal planning app market is projected at **$830M in 2025, growing at 24.9% CAGR**. Competitors like Mealime and PlateJoy charge $5.99–$12.99/month with millions of subscribers. The unlock here is using GPT-4o to make meal planning feel like talking to a nutritionist — conversational, adaptive, opinionated — rather than a static recipe database. Average user cooks 4–5x/week = very high DAU. High DAU = strong retention = strong LTV. Grocery list integration creates daily utility that drives habit. **Estimated path to $5K MRR: 8–12 weeks.**

---

## 2. Target Audience

- **Primary:** Health-conscious adults (25–45) who cook at home but lack a plan
- **Secondary:** People managing dietary restrictions (keto, vegan, gluten-free, diabetic)
- **Tertiary:** Parents planning family meals, meal-preppers, gym-goers tracking macros
- **Pain point:** "What's for dinner?" is the most Googled food question daily. AI removes decision fatigue.

---

## 3. Core Features (MVP)

### 3.1 Onboarding — Dietary Profile Setup
1. Welcome screen with animated food illustrations
2. Profile quiz (5 steps, progress bar):
   - **Goal:** Lose weight / Maintain / Build muscle / Eat healthier
   - **Diet type:** No restrictions / Vegetarian / Vegan / Keto / Paleo / Gluten-free / Diabetic-friendly
   - **Allergies:** Nuts / Dairy / Shellfish / Eggs / Soy / Gluten (multi-select)
   - **Household size:** 1 / 2 / 3-4 / 5+ people
   - **Cooking skill & time:** Quick (under 20 min) / Easy (20–40 min) / I love cooking (any)
3. Calorie/macro target setup (optional — auto-calculated from goal)
4. Paywall shown after quiz completion

### 3.2 Weekly Meal Plan Generation
- "Generate My Week" button → full 7-day plan created by AI
- Each day shows: Breakfast / Lunch / Dinner / Snack (optional)
- Plan displayed as a scrollable week calendar view
- Each meal card shows: dish name, photo (from Unsplash API or static library), macro summary
- "Regenerate" per meal: tap → AI replaces just that meal ("not feeling pasta?")
- "Swap" per ingredient: e.g., "replace chicken with tofu" → plan updates
- Lock meals you love: lock icon keeps them during next regeneration

### 3.3 AI Nutrition Chat ("Ask NutriPlan")
- Conversational AI nutritionist tab
- Example queries the app surfaces:
  - "What can I eat on keto that isn't boring?"
  - "Is my current plan good for weight loss?"
  - "How do I add more protein without meat?"
  - "I ate a burger today, help me balance it"
- AI has full context of user's dietary profile and current week's plan
- Responses include: reasoning + adjusted meal suggestions + macro impact

### 3.4 Grocery List
- Auto-generated from the week's meal plan
- Smart aggregation: "chicken breast 800g" instead of 4× "200g chicken breast"
- Organized by supermarket aisle category: Produce / Meat / Dairy / Pantry / Frozen
- Check-off items as you shop (strikethrough)
- "Send to Notes" / "Share list" (plain text export)
- Optional: Instacart deep link integration for supported regions

### 3.5 Recipe Detail View
- Ingredient list with quantity (auto-scales to serving size)
- Step-by-step instructions (numbered, large text)
- Macro breakdown: Calories / Protein / Carbs / Fat (ring chart)
- Cooking timer (in-app, per step)
- "Save to Favorites" (bookmarks recipe permanently)
- "I cooked this!" → marks as logged for the day

### 3.6 Nutrition Tracker (Daily Log)
- Home screen widget: today's meals with macro progress bars
- Tap meal to log it as eaten (or skip)
- Running daily calorie/macro counter
- Weekly adherence score: "You followed your plan 5/7 days this week — great work! 🎉"

### 3.7 Favorites & History
- Saved recipes library (filterable by meal type, diet, time)
- Past week's plans archived (tap to re-activate any previous week)
- "Most Cooked" section: your top 5 go-to meals

### 3.8 Paywall & Subscription
- **Free:** 3-day trial plan, no grocery list, no AI chat
- **Monthly:** $9.99/month — unlimited plans, grocery list, AI chat, 5 regenerations/day
- **Annual:** $59.99/year — everything + unlimited regenerations + advanced macros + 3-day free trial
- Paywall presented after onboarding quiz (high-intent moment)

---

## 4. Technical Architecture

### 4.1 Tech Stack
```
iOS App:         SwiftUI + Combine
Navigation:      NavigationStack + TabView
State:           @StateObject / @ObservableObject + @AppStorage
Local Storage:   Core Data (meal plans, favorites, shopping list)
Cloud Sync:      CloudKit (cross-device)
AI:              OpenAI GPT-4o API (meal plan generation + chat)
Images:          Unsplash API (free tier) OR pre-curated static image set
Charts:          Swift Charts (macro ring chart, weekly adherence)
Subscriptions:   RevenueCat iOS SDK
Notifications:   UNUserNotificationCenter (daily "time to plan dinner" reminder)
Analytics:       PostHog
```

### 4.2 Backend
```
AI Proxy:        Supabase Edge Functions (wraps OpenAI calls, hides API key)
Auth:            Sign in with Apple + Supabase Auth
Database:        Supabase PostgreSQL (user profiles, sync)
Recipe Cache:    Supabase stores generated recipes to avoid redundant API calls
                 (same recipe requested by 100 users = only 1 OpenAI call)
```

### 4.3 Data Models

```swift
// MealPlan
struct MealPlan: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let weekStartDate: Date           // Monday of that week
    var days: [DayPlan]               // 7 DayPlan objects
    var isActive: Bool
}

// DayPlan
struct DayPlan: Codable, Identifiable {
    let id: UUID
    let dayOfWeek: Int                // 1 = Monday ... 7 = Sunday
    var breakfast: Recipe?
    var lunch: Recipe?
    var dinner: Recipe
    var snack: Recipe?
    var isLocked: [MealSlot: Bool]    // user-locked meals
}

// Recipe
struct Recipe: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String
    let imageURL: URL?
    let prepTimeMinutes: Int
    let servings: Int
    var ingredients: [Ingredient]
    var steps: [String]
    var macros: Macros
    var dietTags: [DietTag]           // ["keto", "high-protein", "quick"]
    var isFavorited: Bool
}

// Ingredient
struct Ingredient: Codable {
    let name: String
    let quantity: Double
    let unit: String                  // "g", "cup", "tbsp", "whole"
    let category: GroceryCategory    // for list grouping
}

// Macros
struct Macros: Codable {
    let calories: Int
    let proteinG: Double
    let carbsG: Double
    let fatG: Double
    let fiberG: Double
}

// UserDietaryProfile (AppStorage / Supabase)
struct DietaryProfile: Codable {
    var goal: NutritionGoal
    var dietType: DietType
    var allergies: Set<Allergen>
    var householdSize: Int
    var cookingTimePreference: CookingTime
    var dailyCalorieTarget: Int       // auto-calculated or user-set
    var dailyMacroTargets: Macros
}

enum NutritionGoal: String, CaseIterable { case loseWeight, maintain, buildMuscle, eatHealthier }
enum DietType: String, CaseIterable { case none, vegetarian, vegan, keto, paleo, glutenFree, diabeticFriendly }
enum GroceryCategory: String, CaseIterable { case produce, meat, dairy, pantry, frozen, bakery }
```

### 4.4 AI Meal Plan Generation

```swift
class MealPlanService: ObservableObject {

    // Generates a full 7-day meal plan
    func generateWeeklyPlan(profile: DietaryProfile) async throws -> MealPlan {
        let prompt = buildWeeklyPlanPrompt(profile: profile)
        // Call Supabase Edge Function → OpenAI
        // Response: JSON with 7 days × 3-4 meals each
        // Parse into MealPlan object
        // Cache to Core Data
    }

    // Replace a single meal slot
    func regenerateMeal(
        slot: MealSlot,
        dayPlan: DayPlan,
        profile: DietaryProfile,
        exclusions: [String]          // meals already in the plan to avoid repeats
    ) async throws -> Recipe { ... }

    // AI Chat
    func chat(
        messages: [ChatMessage],
        profile: DietaryProfile,
        currentPlan: MealPlan
    ) async throws -> String { ... }

    // Prompt builder
    private func buildWeeklyPlanPrompt(profile: DietaryProfile) -> String {
        """
        Create a 7-day meal plan (Monday–Sunday) for a person with these requirements:
        - Goal: \(profile.goal.rawValue)
        - Diet type: \(profile.dietType.rawValue)
        - Allergies to avoid: \(profile.allergies.map(\.rawValue).joined(separator: ", "))
        - Household size: \(profile.householdSize) people
        - Cooking time preference: \(profile.cookingTimePreference.rawValue)
        - Daily calorie target: \(profile.dailyCalorieTarget) kcal
        
        Return ONLY valid JSON in this exact format:
        {
          "days": [
            {
              "dayOfWeek": 1,
              "breakfast": { "name": "...", "description": "...", "prepTimeMinutes": 10, "ingredients": [...], "steps": [...], "macros": {...} },
              "lunch": { ... },
              "dinner": { ... }
            },
            ...
          ]
        }
        
        Rules:
        - No repeated main proteins across consecutive days
        - At least 3 different cuisines across the week
        - Breakfast under 15 min prep, dinners can be up to preferred cooking time
        - Accurate macros (within 10% of targets)
        """
    }
}
```

### 4.5 Grocery List Generation

```swift
class GroceryListService {
    func generateList(from plan: MealPlan) -> [GroceryCategory: [AggregatedIngredient]] {
        var ingredientMap: [String: AggregatedIngredient] = [:]
        
        for day in plan.days {
            let allMeals = [day.breakfast, day.lunch, day.dinner, day.snack].compactMap { $0 }
            for meal in allMeals {
                for ingredient in meal.ingredients {
                    // Scale by household size, aggregate same ingredients
                    if ingredientMap[ingredient.name] != nil {
                        ingredientMap[ingredient.name]!.quantity += ingredient.quantity * Double(profile.householdSize)
                    } else {
                        ingredientMap[ingredient.name] = AggregatedIngredient(ingredient: ingredient, profile: profile)
                    }
                }
            }
        }
        
        // Group by GroceryCategory, sort alphabetically within each group
        return Dictionary(grouping: ingredientMap.values, by: \.category)
    }
}
```

### 4.6 File Structure
```
NutriPlanAI/
├── App/
│   ├── NutriPlanAIApp.swift           # @main, RevenueCat, Core Data setup
│   └── AppDelegate.swift
├── CoreData/
│   ├── NutriPlan.xcdatamodeld
│   └── PersistenceController.swift
├── Models/
│   ├── MealPlan.swift
│   ├── Recipe.swift
│   ├── Ingredient.swift
│   ├── DietaryProfile.swift
│   └── Macros.swift
├── Services/
│   ├── MealPlanService.swift          # AI plan generation
│   ├── GroceryListService.swift       # List aggregation
│   ├── RecipeCacheService.swift       # Core Data read/write
│   ├── SubscriptionService.swift      # RevenueCat
│   └── NotificationService.swift
├── ViewModels/
│   ├── OnboardingViewModel.swift
│   ├── HomeViewModel.swift
│   ├── MealPlanViewModel.swift
│   ├── RecipeDetailViewModel.swift
│   ├── GroceryListViewModel.swift
│   ├── ChatViewModel.swift
│   └── ProgressViewModel.swift
├── Views/
│   ├── Onboarding/
│   │   ├── WelcomeView.swift
│   │   ├── ProfileQuizView.swift      # 5-step quiz
│   │   └── PaywallView.swift
│   ├── Home/
│   │   ├── HomeView.swift             # Today's meals + macro bar
│   │   └── DailyMacroRingView.swift   # Swift Charts
│   ├── MealPlan/
│   │   ├── WeekPlanView.swift         # 7-day horizontal scroll
│   │   ├── DayPlanView.swift          # Single day: 3 meal cards
│   │   ├── MealCardView.swift
│   │   └── RegenerateSheet.swift     # Swap/regenerate single meal
│   ├── Recipe/
│   │   ├── RecipeDetailView.swift
│   │   ├── IngredientsView.swift
│   │   ├── StepsView.swift
│   │   └── MacroBreakdownView.swift
│   ├── Grocery/
│   │   ├── GroceryListView.swift
│   │   └── GroceryItemRow.swift
│   ├── Chat/
│   │   ├── NutriChatView.swift
│   │   └── SuggestedPromptsView.swift
│   ├── Progress/
│   │   ├── WeeklyAdherenceView.swift
│   │   └── FavoritesView.swift
│   └── Settings/
│       └── SettingsView.swift
└── Widgets/
    └── TodaysMealsWidget.swift        # Home screen widget: today's plan
```

---

## 5. Screen-by-Screen UI Specification

### Screen 1: Welcome
```
Full-screen: animated food illustrations (avocado, salmon, salad) floating gently
Background: fresh green gradient (#2D6A4F → #52B788)
Headline: "Eat well, effortlessly" (white, large serif)
Subtitle: "Your AI nutritionist plans every meal, every week"
CTA: "Build My Plan" (white button, green text)
Secondary: "Sign in" (white underlined text)
```

### Screen 2: Profile Quiz
```
5-step stepper (animated progress bar at top)
Each step: full-screen card with question + selection options
Card options: large pill buttons (multi-select where needed)
Navigation: swipe right to go back, "Next" button bottom right
Smooth horizontal slide transition between steps
Final step: "Creating your personalized plan..." loading animation (3 seconds, fake progress bar) → builds anticipation before paywall
```

### Screen 3: Home Tab (Today)
```
Top: "Good morning, [Name]" + date
Macro ring widget: large circular chart showing today's cal/protein/carb/fat progress
Today's meal cards: Breakfast | Lunch | Dinner cards (horizontal scroll)
Each card: photo thumbnail + meal name + prep time + "Log" button
Bottom quick actions: "Plan this week" / "Shopping list" / "Ask NutriPlan"
```

### Screen 4: Week Plan View
```
Horizontal date selector at top (Monday–Sunday, swipe)
Selected day shows 3 meal cards stacked vertically
Each card: 
  - Meal type badge (BREAKFAST / LUNCH / DINNER)
  - Full-width food photo (aspect ratio 16:9)
  - Meal name (bold), macro summary (Protein 32g • Carbs 45g • Fat 18g)
  - Two action buttons: 🔒 Lock | 🔄 Swap
Top-right: "Regenerate Week" button (circular arrows icon)
```

### Screen 5: Recipe Detail
```
Full-screen image header (parallax scroll)
Back button top left (white, shadowed)
Name below fold: large title
Prep time badge | Serving size stepper (adjusts quantities)
Tab bar: Ingredients | Steps | Macros
Ingredients tab: checkable ingredient list (tap to check off)
Steps tab: numbered steps, large tap-to-reveal format
Macros tab: ring chart + bar chart breakdown
Floating bottom button: "Start Cooking" → opens step-by-step timer mode
```

### Screen 6: Grocery List
```
Header: "Shopping List — Week of [date]"
Edit/Check-all toolbar
Sections by category (collapsible):
  🥬 Produce (8 items)
  🥩 Meat & Fish (4 items)
  🧀 Dairy & Eggs (3 items)
  🫙 Pantry (6 items)
Each item row: quantity + unit + name, checkmark (strikethrough on check)
Bottom bar: "Share List" button (exports as plain text)
```

### Screen 7: Paywall
```
Background: warm gradient (#FF6B35 → #F7C59F) 
Top: food illustration / animation
"Plan smarter. Eat better." headline
Feature list:
  🍽 Full 7-day meal plans every week
  🤖 AI nutritionist chat anytime
  🛒 Smart grocery lists auto-generated
  📊 Macro tracking & goals
  ♻️ Unlimited meal swaps
Pricing cards (Annual highlighted):
  Monthly: $9.99/month
  Annual: $59.99/year (Save 50% • 3-day free trial)
"Try Free for 3 Days" CTA
"Terms" | "Privacy" | "Restore" at bottom
```

---

## 6. Monetization Strategy

| Tier | Price | Features |
|------|-------|----------|
| Free | $0 | 3-day plan only, no grocery list, no AI chat |
| Monthly | $9.99/mo | Full weekly plans, grocery list, AI chat, 5 swaps/day |
| Annual | $59.99/yr | All features + unlimited swaps + 3-day trial |

**Unit Economics:**
```
Monthly installs:       4,000
Quiz completion:        70% = 2,800 hit paywall
Free trial start:       25% = 700
Convert to paid:        20% = 140 paid users
Annual (65%):           91 × $59.99 = $5,459
Monthly (35%):          49 × $9.99 = $490
Gross MRR:              ~$5,949
Apple cut (30%):        -$1,785
OpenAI API costs:       ~$350 (GPT-4o @ ~$2.50/plan, cached recipes save 60%)
Infrastructure:         ~$50
Net Profit:             ~$3,764/month at 4K installs
```

---

## 7. Revenue Projection

| Monthly Installs | Paying Users | Gross MRR | Net Profit |
|-----------------|-------------|-----------|------------|
| 1,000 | 35 | ~$1,500 | ~$700 |
| 4,000 | 140 | ~$5,949 | ~$3,764 |
| 15,000 | 525 | ~$22,000 | ~$14,500 |
| 60,000 | 2,100 | ~$88,000 | ~$58,000 |

**Profit Verdict: ⭐⭐⭐⭐⭐ HIGH**  
$830M market, 24.9% CAGR. Strong daily-use habit (cooking). Grocery list feature drives DAU. Widget creates passive engagement. Health & Fitness category converts at premium. Recipe caching dramatically cuts OpenAI costs at scale.

---

## 8. App Store Listing

**App Name:** NutriPlan AI — Meal Planner  
**Subtitle:** Weekly Recipes & Grocery Lists  
**Keywords:** meal planner, AI meal plan, recipe planner, grocery list, keto meal plan, vegan meal plan, meal prep, nutrition tracker, healthy recipes, weekly planner  

**Description:**
```
Stop asking "what's for dinner?" — let your AI nutritionist decide.

NutriPlan AI creates your entire week of personalized meals in seconds. 
Tell us your diet, goals, and how long you like to cook. We handle the rest.

✓ Full 7-day meal plans generated by AI
✓ Smart grocery lists, organized by store section
✓ Swap any meal with one tap
✓ Ask your AI nutritionist anything
✓ Track macros and daily calories
✓ Keto, vegan, gluten-free, diabetic-friendly & more
```

---

## 9. Technical Cost Optimization

- **Recipe caching:** Store every generated recipe in Supabase. If 2 users want keto chicken dinners, serve cached recipe = 0 API calls.
- **Plan templating:** Pre-generate 50 "base plans" per diet type. AI personalizes from template = shorter prompt = cheaper call.
- **GPT-4o-mini for chat:** Full plan generation uses GPT-4o (better JSON reliability). Chat uses GPT-4o-mini (10x cheaper, fast enough).
- **Batch generation:** Generate entire week in one API call (not 21 separate calls).

---

## 10. Growth Strategy

1. **Pinterest:** Recipe photos are Pinterest gold — auto-generate shareable recipe cards
2. **TikTok:** "AI meal prepped my whole week — here's what I ate" format
3. **Food bloggers:** Partner with micro-influencers in keto/vegan niches
4. **Apple Health integration:** Write meal data to HealthKit → shows in Apple Health app → free discovery
5. **Widgets:** Home screen widget showing today's meals = organic marketing when friends see it
