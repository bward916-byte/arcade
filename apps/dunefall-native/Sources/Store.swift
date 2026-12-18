import Foundation
import StoreKit

/// The one thing for sale: the four towns down the river past the first. Bought once, kept for good.
@MainActor
final class Store {
    static let id = "com.brianward.dunefall.fullgame"
    private static let key = "dunefall.full"
    var product: Product?
    var onChange: (() -> Void)?
    var owned: Bool { return UserDefaults.standard.bool(forKey: Store.key) }

    func start() {
        Task { [weak self] in
            for await r in StoreKit.Transaction.updates {
                if case .verified(let tx) = r, tx.productID == Store.id {
                    self?.grant(tx.revocationDate == nil)
                    await tx.finish()
                }
            }
        }
        Task { [weak self] in await self?.refresh() }
    }

    func grant(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: Store.key)
        onChange?()
    }

    /// Looks the product up, and checks whether this Apple ID already owns it.
    func refresh() async {
        if let list = try? await Product.products(for: [Store.id]), let p = list.first { product = p; onChange?() }
        for await r in StoreKit.Transaction.currentEntitlements {
            if case .verified(let tx) = r, tx.productID == Store.id, tx.revocationDate == nil { grant(true) }
        }
    }

    private var busy = false
    func buy() async -> Bool {
        // one purchase at a time: a second tap while the store's sheet is on its way must not queue another
        if busy { return false }
        busy = true
        defer { busy = false }
        // already owned on this Apple ID: hand it over without asking the store to sell it again
        for await r in StoreKit.Transaction.currentEntitlements {
            if case .verified(let tx) = r, tx.productID == Store.id, tx.revocationDate == nil { grant(true); return true }
        }
        guard let p = product, let res = try? await p.purchase() else { return false }
        if case .success(let v) = res, case .verified(let tx) = v {
            await tx.finish()
            grant(true)
            return true
        }
        return false
    }

    func restore() async -> Bool {
        try? await AppStore.sync()
        await refresh()
        return owned
    }
}
