import SwiftUI
import RevenueCat

@main
struct NutriPlanAIApp: App {
    @StateObject private var sub = SubscriptionService.shared
    let persistence = PersistenceController.shared

    init() { Purchases.configure(withAPIKey: "appl_placeholder_revenuecat_key") }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environmentObject(sub)
        }
    }
}
