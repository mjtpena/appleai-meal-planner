import SwiftUI

struct OnboardingView: View {
    @StateObject private var vm = OnboardingViewModel()
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex:"2D6A4F"), Color(hex:"52B788")], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 0) {
                TabView(selection: $vm.step) {
                    GoalStepView(profile: $vm.profile, step: $vm.step).tag(0)
                    DietStepView(profile: $vm.profile, step: $vm.step).tag(1)
                    HouseholdStepView(profile: $vm.profile) {
                        vm.saveProfile(); showPaywall = true
                    }.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .preferredColorScheme(.dark)
    }
}

struct GoalStepView: View {
    @Binding var profile: DietaryProfile; @Binding var step: Int
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("What's your goal?").font(.largeTitle.bold()).foregroundStyle(.white)
            ForEach(NutritionGoal.allCases, id: \.self) { goal in
                Button(goal.rawValue) { profile.goal = goal; withAnimation { step = 1 } }
                    .frame(maxWidth:.infinity).padding()
                    .background(profile.goal == goal ? Color.white.opacity(0.3) : Color.white.opacity(0.15))
                    .cornerRadius(14).foregroundStyle(.white)
            }
            Spacer()
        }.padding()
    }
}

struct DietStepView: View {
    @Binding var profile: DietaryProfile; @Binding var step: Int
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Any dietary restrictions?").font(.largeTitle.bold()).foregroundStyle(.white).multilineTextAlignment(.center)
            ForEach(DietType.allCases, id: \.self) { d in
                Button(d.rawValue) { profile.dietType = d; withAnimation { step = 2 } }
                    .frame(maxWidth:.infinity).padding()
                    .background(profile.dietType == d ? Color.white.opacity(0.3) : Color.white.opacity(0.15))
                    .cornerRadius(14).foregroundStyle(.white)
            }
            Spacer()
        }.padding()
    }
}

struct HouseholdStepView: View {
    @Binding var profile: DietaryProfile; let onDone: () -> Void
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Household size?").font(.largeTitle.bold()).foregroundStyle(.white)
            HStack(spacing: 20) {
                ForEach(1...4, id:\.self) { n in
                    Button("\(n)") { profile.householdSize = n }
                        .font(.title.bold())
                        .frame(width:70, height:70)
                        .background(profile.householdSize == n ? Color.white : Color.white.opacity(0.2))
                        .foregroundStyle(profile.householdSize == n ? Color(hex:"2D6A4F") : .white)
                        .clipShape(Circle())
                }
                Button("5+") { profile.householdSize = 5 }
                    .font(.title.bold())
                    .frame(width:70, height:70)
                    .background(profile.householdSize == 5 ? Color.white : Color.white.opacity(0.2))
                    .foregroundStyle(profile.householdSize == 5 ? Color(hex:"2D6A4F") : .white)
                    .clipShape(Circle())
            }
            Spacer()
            Button("Build My Plan 🥗") { onDone() }
                .font(.headline.bold()).foregroundStyle(Color(hex:"2D6A4F"))
                .frame(maxWidth:.infinity).padding()
                .background(.white).cornerRadius(14)
        }.padding()
    }
}
