import SwiftUI

struct WeekPlanView: View {
    @StateObject private var vm = MealPlanViewModel()
    @State private var showGenConfirm = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let plan = vm.currentPlan {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(plan.days.indices, id:\.self) { i in
                                Button(plan.days[i].dayName.prefix(3).description) { vm.selectedDayIndex = i }
                                    .font(vm.selectedDayIndex == i ? .headline : .subheadline)
                                    .foregroundStyle(vm.selectedDayIndex == i ? .white : .primary)
                                    .padding(.horizontal, 16).padding(.vertical, 8)
                                    .background(vm.selectedDayIndex == i ? Color(hex:"2D6A4F") : Color.gray.opacity(0.1))
                                    .cornerRadius(20)
                            }
                        }.padding()
                    }

                    if let day = vm.selectedDay {
                        ScrollView {
                            VStack(spacing: 16) {
                                if let b = day.breakfast { RecipeCard(recipe: b, mealType: "Breakfast") }
                                if let l = day.lunch { RecipeCard(recipe: l, mealType: "Lunch") }
                                RecipeCard(recipe: day.dinner, mealType: "Dinner")
                            }.padding()
                        }
                    }
                } else if vm.isGenerating {
                    Spacer(); ProgressView("Generating your meal plan..."); Spacer()
                } else {
                    Spacer()
                    Button("Generate Meal Plan 🥗") { Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) } }
                        .font(.headline.bold()).foregroundStyle(.white)
                        .frame(maxWidth:.infinity).padding()
                        .background(Color(hex:"2D6A4F")).cornerRadius(14).padding()
                    Spacer()
                }
            }
            .navigationTitle("This Week")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Regenerate") { Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) } }
                        .foregroundStyle(Color(hex:"2D6A4F"))
                }
            }
        }
    }
}

struct RecipeCard: View {
    let recipe: Recipe; let mealType: String
    var body: some View {
        VStack(alignment:.leading, spacing:12) {
            HStack {
                Text(mealType).font(.caption.bold()).foregroundStyle(Color(hex:"2D6A4F"))
                    .padding(.horizontal,10).padding(.vertical,4).background(Color(hex:"2D6A4F").opacity(0.1)).cornerRadius(6)
                Spacer()
                Label("\(recipe.prepTimeMinutes) min", systemImage:"clock").font(.caption).foregroundStyle(.secondary)
            }
            Text(recipe.name).font(.headline)
            HStack(spacing:16) {
                MacroBadge(label:"Cal", value:"\(recipe.macros.calories)")
                MacroBadge(label:"Protein", value:"\(Int(recipe.macros.proteinG))g")
                MacroBadge(label:"Carbs", value:"\(Int(recipe.macros.carbsG))g")
                MacroBadge(label:"Fat", value:"\(Int(recipe.macros.fatG))g")
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color:.black.opacity(0.06), radius:8, y:2)
    }
}

struct MacroBadge: View {
    let label, value: String
    var body: some View { VStack { Text(value).font(.caption.bold()); Text(label).font(.caption2).foregroundStyle(.secondary) } }
}
