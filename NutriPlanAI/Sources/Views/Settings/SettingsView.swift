import SwiftUI

struct SettingsView: View {
    @AppStorage("userName") private var name = ""
    @State private var apiKey = ""
    @EnvironmentObject private var sub: SubscriptionService

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Name", text: $name).multilineTextAlignment(.trailing)
                    }
                }
                Section("API") {
                    SecureField("OpenAI API Key", text: $apiKey)
                        .onChange(of: apiKey) { _, newValue in
                            if newValue.isEmpty {
                                KeychainService.shared.delete(forKey: "openAIKey")
                            } else {
                                KeychainService.shared.save(newValue, forKey: "openAIKey")
                            }
                        }
                    Text("Required for AI meal generation. Without it, sample plans are shown.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("Subscription") {
                    HStack {
                        Text("Plan")
                        Spacer()
                        Text(sub.tier.rawValue.capitalized).foregroundStyle(Color(hex: "2D6A4F"))
                    }
                    Button("Restore Purchases") { Task { try? await sub.restore() } }
                        .foregroundStyle(Color(hex: "2D6A4F"))
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                apiKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""
            }
        }
    }
}
