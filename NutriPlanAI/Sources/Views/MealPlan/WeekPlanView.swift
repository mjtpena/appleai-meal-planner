import SwiftUI

struct WeekPlanView: View {
    @EnvironmentObject private var vm: MealPlanViewModel
    @State private var showError = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let plan = vm.currentPlan {
                    // Day selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(plan.days.indices, id: \.self) { i in
                                Button(plan.days[i].dayName.prefix(3).description) {
                                    vm.selectedDayIndex = i
                                }
                                .font(vm.selectedDayIndex == i ? .headline : .subheadline)
                                .foregroundStyle(vm.selectedDayIndex == i ? .white : .primary)
                                .padding(.horizontal, 16).padding(.vertical, 8)
                                .background(vm.selectedDayIndex == i ? Color(hex: "2D6A4F") : Color(.secondarySystemBackground))
                                .cornerRadius(20)
                                .accessibilityLabel("\(plan.days[i].dayName)\(vm.selectedDayIndex == i ? ", selected" : "")")
                            }
                        }.padding()
                    }

                    if let day = vm.selectedDay {
                        ScrollView {
                            VStack(spacing: 16) {
                                if let b = day.breakfast {
                                    RecipeCard(recipe: b, mealType: "Breakfast") {
                                        Task { await vm.swapMeal(dayIndex: vm.selectedDayIndex, mealType: "breakfast") }
                                    }
                                }
                                if let l = day.lunch {
                                    RecipeCard(recipe: l, mealType: "Lunch") {
                                        Task { await vm.swapMeal(dayIndex: vm.selectedDayIndex, mealType: "lunch") }
                                    }
                                }
                                RecipeCard(recipe: day.dinner, mealType: "Dinner") {
                                    Task { await vm.swapMeal(dayIndex: vm.selectedDayIndex, mealType: "dinner") }
                                }
                            }
                            .padding()
                            .padding(.bottom, 8)
                        }
                    }
                } else if vm.isGenerating {
                    Spacer()
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(Color(hex: "2D6A4F"))
                        Text("Crafting your perfect week...")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text(vm.generationTips[vm.tipIndex])
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .animation(.easeInOut, value: vm.tipIndex)
                    }
                    Spacer()
                } else {
                    Spacer()
                    VStack(spacing: 20) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 64))
                            .foregroundStyle(Color(hex: "2D6A4F").opacity(0.6))
                        Text("No meal plan yet")
                            .font(.title2.bold())
                        Text("Generate your personalized 7-day plan with AI-powered nutrition recommendations.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Button("Generate Meal Plan 🥗") {
                            Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) }
                        }
                        .font(.headline.bold()).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding()
                        .background(Color(hex: "2D6A4F")).cornerRadius(14).padding(.horizontal)
                    }
                    Spacer()
                }
            }
            .navigationTitle("This Week")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if vm.isSwapping {
                        ProgressView().scaleEffect(0.8).tint(Color(hex: "2D6A4F"))
                    } else {
                        Button("Regenerate") {
                            Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) }
                        }
                        .foregroundStyle(Color(hex: "2D6A4F"))
                    }
                }
            }
            .alert("Something went wrong", isPresented: $showError) {
                Button("Retry") { Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) } }
                Button("Dismiss", role: .cancel) { vm.error = nil }
            } message: {
                Text(vm.error ?? "")
            }
            .onChange(of: vm.error) { _, newError in
                showError = newError != nil
            }
        }
    }
}

struct RecipeCard: View {
    let recipe: Recipe
    let mealType: String
    var onSwap: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(mealType)
                    .font(.caption.bold())
                    .foregroundStyle(Color(hex: "2D6A4F"))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color(hex: "2D6A4F").opacity(0.1))
                    .cornerRadius(6)
                Spacer()
                if let onSwap {
                    Button(action: onSwap) {
                        Label("Swap", systemImage: "arrow.triangle.2.circlepath")
                            .font(.caption)
                    }
                    .foregroundStyle(Color(hex: "2D6A4F"))
                    .accessibilityLabel("Swap \(mealType)")
                }
                Label("\(recipe.prepTimeMinutes) min", systemImage: "clock")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Text(recipe.name).font(.headline)
            if !recipe.description.isEmpty {
                Text(recipe.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            HStack(spacing: 16) {
                MacroBadge(label: "Cal", value: "\(recipe.macros.calories)")
                MacroBadge(label: "Protein", value: "\(Int(recipe.macros.proteinG))g")
                MacroBadge(label: "Carbs", value: "\(Int(recipe.macros.carbsG))g")
                MacroBadge(label: "Fat", value: "\(Int(recipe.macros.fatG))g")
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

struct MacroBadge: View {
    let label, value: String
    var body: some View {
        VStack {
            Text(value).font(.caption.bold())
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }
}
