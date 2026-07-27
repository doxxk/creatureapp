import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(StoreManager.self) private var storeManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)

                Text("Creature Premium")
                    .font(.largeTitle.bold())

                VStack(alignment: .leading, spacing: 12) {
                    FeatureRow(icon: "barcode.viewfinder", text: "Scan barcodes to log food instantly")
                    FeatureRow(icon: "sparkles", text: "AI-powered meal estimates from a text description")
                    FeatureRow(icon: "square.stack.3d.up.fill", text: "Unlimited food history and trends")
                }
                .padding(.horizontal)

                if storeManager.products.isEmpty {
                    ProgressView()
                } else {
                    ForEach(storeManager.products) { product in
                        Button {
                            Task { await storeManager.purchase(product) }
                        } label: {
                            VStack {
                                Text(product.displayName).font(.headline)
                                Text(product.displayPrice).font(.subheadline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white)
                        }
                        .disabled(storeManager.purchaseInProgress)
                    }
                }

                Button("Restore purchases") {
                    Task { await storeManager.restorePurchases() }
                }
                .font(.footnote)

                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onChange(of: storeManager.isPremium) {
                if storeManager.isPremium { dismiss() }
            }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(.tint).frame(width: 24)
            Text(text)
        }
    }
}
