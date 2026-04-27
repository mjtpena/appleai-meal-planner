import SwiftUI

struct MainTabView: View {
    @StateObject private var mealPlanVM = MealPlanViewModel()

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            WeekPlanView()
                .tabItem { Label("This Week", systemImage: "calendar") }
            GroceryView()
                .tabItem { Label("Grocery", systemImage: "cart.fill") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .tint(Color(hex: "2D6A4F"))
        .environmentObject(mealPlanVM)
    }
}
