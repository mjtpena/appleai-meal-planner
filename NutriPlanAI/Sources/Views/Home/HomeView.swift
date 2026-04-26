import SwiftUI

struct HomeView: View {
    @StateObject private var vm = MealPlanViewModel()
    @AppStorage("userName") private var name = "Friend"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading, spacing:20) {
                    Text("Good \(Calendar.current.component(.hour,from:Date())<12 ? "morning" : "evening"), \(name) 🥗")
                        .font(.title2.bold())

                    if vm.isGenerating {
                        HStack { ProgressView(); Text("Generating your meal plan...").foregroundStyle(.secondary) }.padding()
                    } else if let plan = vm.currentPlan {
                        TodayMealsCard(day: plan.days.first)
                    } else {
                        Button("Generate This Week's Plan ✨") {
                            Task { await vm.generate(profile: OnboardingViewModel.loadProfile()) }
                        }
                        .font(.headline.bold()).foregroundStyle(.white)
                        .frame(maxWidth:.infinity).padding()
                        .background(Color(hex:"2D6A4F")).cornerRadius(14)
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
        VStack(alignment:.leading, spacing:12) {
            Text("Today's Meals").font(.headline)
            if let d = day {
                if let b = d.breakfast { MealChip(emoji:"🌅", type:"Breakfast", name:b.name) }
                if let l = d.lunch { MealChip(emoji:"☀️", type:"Lunch", name:l.name) }
                MealChip(emoji:"🌙", type:"Dinner", name:d.dinner.name)
            }
        }
        .padding().background(Color(hex:"2D6A4F").opacity(0.08)).cornerRadius(16)
    }
}

struct MealChip: View {
    let emoji, type, name: String
    var body: some View {
        HStack { Text(emoji); VStack(alignment:.leading) { Text(type).font(.caption).foregroundStyle(.secondary); Text(name).font(.subheadline.bold()) }; Spacer() }
    }
}
