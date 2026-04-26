import SwiftUI
import RevenueCat

struct PaywallView: View {
    @EnvironmentObject private var sub: SubscriptionService
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPkg: Package?
    @AppStorage("hasOnboarded") private var hasOnboarded = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("🥗").font(.system(size: 60)).padding(.top, 40)
                Text("Eat Well, Effortlessly").font(.largeTitle.bold())
                VStack(alignment:.leading, spacing:12) {
                    PRow("Full 7-day meal plans every week")
                    PRow("Smart grocery lists auto-generated")
                    PRow("AI nutritionist chat anytime")
                    PRow("Unlimited meal swaps")
                    PRow("Macro tracking & goals")
                }.padding().background(Color.green.opacity(0.08)).cornerRadius(16)

                if let off = sub.offerings?.current {
                    ForEach(off.availablePackages, id:\.identifier) { pkg in
                        Button { selectedPkg = pkg } label: {
                            HStack {
                                VStack(alignment:.leading) {
                                    Text(pkg.storeProduct.localizedTitle).font(.headline)
                                    Text(pkg.storeProduct.localizedPriceString).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedPkg?.identifier == pkg.identifier { Image(systemName:"checkmark.circle.fill").foregroundStyle(Color(hex:"2D6A4F")) }
                            }
                            .padding()
                            .background(selectedPkg?.identifier == pkg.identifier ? Color(hex:"2D6A4F").opacity(0.1) : Color.gray.opacity(0.06))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius:12).stroke(selectedPkg?.identifier == pkg.identifier ? Color(hex:"2D6A4F") : .clear, lineWidth:1.5))
                        }.foregroundStyle(.primary)
                    }
                } else { ProgressView() }

                Button("Try Free for 3 Days") {
                    guard let p = selectedPkg else { return }
                    Task { try? await sub.purchase(package: p); dismiss() }
                }
                .font(.headline.bold()).foregroundStyle(.white)
                .frame(maxWidth:.infinity).padding()
                .background(selectedPkg != nil ? Color(hex:"2D6A4F") : .gray).cornerRadius(14)
                .disabled(selectedPkg == nil)

                Button("Maybe later") { hasOnboarded = true; dismiss() }
                    .foregroundStyle(.secondary).font(.subheadline).padding(.bottom, 24)
            }.padding()
        }
        .task { await sub.loadOfferings() }
    }
}

private struct PRow: View {
    let t: String; init(_ t: String) { self.t = t }
    var body: some View { HStack { Image(systemName:"checkmark").foregroundStyle(Color(hex:"2D6A4F")); Text(t); Spacer() } }
}
