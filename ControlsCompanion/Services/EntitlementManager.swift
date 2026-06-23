import StoreKit
import Foundation

@Observable @MainActor
final class EntitlementManager {
    static let shared = EntitlementManager()
    static let proProductID = "com.danielivlev.ControlsCompanion.lifetime_pro"

    private let defaults = UserDefaults.standard
    private let firstLaunchKey = "CC_FirstLaunchDate"
    private let trialDays = 30

    var isProUser = false
    var isLoadingPurchase = false
    var purchaseError: String?

    private init() {
        if defaults.object(forKey: firstLaunchKey) == nil {
            defaults.set(Date(), forKey: firstLaunchKey)
        }
        Task { await refreshEntitlement() }
    }

    var firstLaunchDate: Date {
        (defaults.object(forKey: firstLaunchKey) as? Date) ?? Date()
    }

    var trialDaysRemaining: Int {
        let elapsed = Calendar.current.dateComponents([.day], from: firstLaunchDate, to: Date()).day ?? 0
        return max(0, trialDays - elapsed)
    }

    var isInTrial: Bool { trialDaysRemaining > 0 }
    var hasAccess: Bool { isProUser || isInTrial }

    func refreshEntitlement() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let tx) = result, tx.productID == Self.proProductID {
                found = true
            }
        }
        isProUser = found
    }

    func purchase() async {
        isLoadingPurchase = true
        purchaseError = nil
        defer { isLoadingPurchase = false }
        do {
            let products = try await Product.products(for: [Self.proProductID])
            guard let product = products.first else {
                purchaseError = "Product not found (\(products.count) loaded). Check StoreKit config is selected in scheme."
                return
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let tx) = verification {
                    await tx.finish()
                    isProUser = true
                }
            case .userCancelled:
                break
            case .pending:
                purchaseError = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    #if DEBUG
    func debugUnlock() { isProUser = true }
    #endif

    func restore() async {
        isLoadingPurchase = true
        purchaseError = nil
        defer { isLoadingPurchase = false }
        do {
            try await AppStore.sync()
            await refreshEntitlement()
        } catch {
            purchaseError = error.localizedDescription
        }
    }
}
