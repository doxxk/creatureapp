import Foundation
import StoreKit
import Observation

/// Product identifiers — must match the In-App Purchases configured in
/// App Store Connect (and mirrored in `Configuration.storekit` for local testing).
enum ProductID {
    static let premiumMonthly = "com.creatureapp.premium.monthly"
    static let premiumYearly = "com.creatureapp.premium.yearly"
    static let all: [String] = [premiumMonthly, premiumYearly]
}

/// Owns the StoreKit 2 purchase flow and the app's single premium entitlement,
/// which unlocks barcode scanning and AI meal estimation.
@Observable
final class StoreManager {
    private(set) var products: [Product] = []
    private(set) var isPremium: Bool = false
    private(set) var purchaseInProgress = false

    private var transactionListener: Task<Void, Never>?

    init() {
        transactionListener = listenForTransactionUpdates()
        Task {
            await loadProducts()
            await refreshEntitlements()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    @MainActor
    func loadProducts() async {
        do {
            products = try await Product.products(for: ProductID.all)
                .sorted { $0.price < $1.price }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    @MainActor
    func purchase(_ product: Product) async {
        purchaseInProgress = true
        defer { purchaseInProgress = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await refreshEntitlements()
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            print("Purchase failed: \(error)")
        }
    }

    @MainActor
    func restorePurchases() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    @MainActor
    func refreshEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               ProductID.all.contains(transaction.productID),
               transaction.revocationDate == nil {
                active = true
            }
        }
        isPremium = active
    }

    private func listenForTransactionUpdates() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self?.refreshEntitlements()
                }
            }
        }
    }
}
