import SwiftUI
import RevenueCat

@main
struct NutriPlanAIApp: App {
    @StateObject private var sub = SubscriptionService.shared
    let persistence = PersistenceController.shared

    init() {
        if let key = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String,
           !key.isEmpty, !key.hasPrefix("REPLACE_WITH") {
            Purchases.configure(withAPIKey: key)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environmentObject(sub)
        }
    }
}
