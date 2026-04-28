import Foundation
import RevenueCat

@MainActor
class SubscriptionService: ObservableObject {
    static let shared = SubscriptionService()
    @Published var tier: SubscriptionTier = .annual  // Unlocked by default; configure RevenueCatAPIKey in Info.plist to enforce paywalls
    @Published var offerings: Offerings?

    private init() { Task { await checkStatus() } }

    func checkStatus() async {
        guard let info = try? await Purchases.shared.customerInfo() else { return }
        if info.entitlements["annual"]?.isActive == true { tier = .annual }
        else if info.entitlements["monthly"]?.isActive == true { tier = .monthly }
    }

    func loadOfferings() async { offerings = try? await Purchases.shared.offerings() }

    func purchase(package: Package) async throws {
        let r = try await Purchases.shared.purchase(package: package)
        if r.customerInfo.entitlements["annual"]?.isActive == true { tier = .annual }
        else if r.customerInfo.entitlements["monthly"]?.isActive == true { tier = .monthly }
    }

    func restore() async throws {
        let info = try await Purchases.shared.restorePurchases()
        if info.entitlements["annual"]?.isActive == true { tier = .annual }
        else if info.entitlements["monthly"]?.isActive == true { tier = .monthly }
    }
}
