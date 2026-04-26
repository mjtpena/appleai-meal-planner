import Foundation

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var profile = DietaryProfile()
    @Published var step = 0

    func saveProfile() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: "dietaryProfile")
        }
        UserDefaults.standard.set(true, forKey: "hasOnboarded")
    }

    static func loadProfile() -> DietaryProfile {
        guard let data = UserDefaults.standard.data(forKey: "dietaryProfile"),
              let profile = try? JSONDecoder().decode(DietaryProfile.self, from: data)
        else { return DietaryProfile() }
        return profile
    }
}
