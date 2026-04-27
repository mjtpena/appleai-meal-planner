import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var vm: MealPlanViewModel
    @AppStorage("userName") private var name = "Friend"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Good \(Calendar.current.component(.hour, from: Date()) < 12 ? "morning" : "evening"), \(name) 🥗")
                        .font(.title2.bold())

                    if vm.isGenerating {
                        VStack(spacing: 12) {
                            ProgressView()
                                .scaleEffect(1.2)
                                .tint(Color(hex: "2D6A4F"))
                            Text(vm.generationTips[vm.tipIndex])
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .animation(.easeInOut, value: vm.tipIndex)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(14)
                    } else if let plan = vm.currentPlan {
                        TodayMealsCard(day: plan.days.first)
                    } else {
                        VStack(spacing: 16) {
                            Image(systemName: "fork.knife.circle")
                                .font(.system(size: 48))
                                .foregroundStyle(Color(hex: "2D6A4F").opacity(0.7))
                            Text("No meal plan yet")
                                .font(.headline)
                            Text("Generate your personalized weekly meal plan with AI-powered nutrition insights.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                            Button("Generate This Week's Plan ✨") {
                                Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) }
                            }
                            .font(.headline.bold()).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).padding()
                            .background(Color(hex: "2D6A4F")).cornerRadius(14)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(16)
                    }

                    if let errorMsg = vm.error {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                            Text(errorMsg)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationTitle("NutriPlan AI")
        }
    }
}

struct TodayMealsCard: View {
    let day: DayPlan?
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Meals").font(.headline)
            if let d = day {
                if let b = d.breakfast { MealChip(emoji: "🌅", type: "Breakfast", name: b.name) }
                if let l = d.lunch { MealChip(emoji: "☀️", type: "Lunch", name: l.name) }
                MealChip(emoji: "🌙", type: "Dinner", name: d.dinner.name)
            }
        }
        .padding()
        .background(Color(hex: "2D6A4F").opacity(0.08))
        .cornerRadius(16)
    }
}

struct MealChip: View {
    let emoji, type, name: String
    var body: some View {
        HStack {
            Text(emoji)
            VStack(alignment: .leading) {
                Text(type).font(.caption).foregroundStyle(.secondary)
                Text(name).font(.subheadline.bold())
            }
            Spacer()
        }
    }
}
