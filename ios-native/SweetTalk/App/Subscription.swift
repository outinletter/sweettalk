import Foundation
import Observation
import StoreKit

/// 연 구독(자동 갱신). 상품 ID는 App Store Connect의 구독 상품과 같아야 한다.
@MainActor @Observable
final class Subscription {
    static let productID = "com.addvalue.sweettalk.yearly"

    var isPremium = false
    var product: Product?
    var loadFailed = false
    var purchasing = false
    var message: String?

    @ObservationIgnored private var updates: Task<Void, Never>?

    init() {
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result { await transaction.finish() }
                await self?.refresh()
            }
        }
        Task { await load() }
    }

    func load() async {
        loadFailed = false
        do {
            product = try await Product.products(for: [Self.productID]).first
            loadFailed = product == nil
        } catch {
            loadFailed = true
        }
        await refresh()
    }

    func refresh() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID, transaction.revocationDate == nil {
                active = true
            }
        }
        isPremium = active
    }

    func purchase() async {
        guard let product, !purchasing else { return }
        purchasing = true
        message = nil
        defer { purchasing = false }
        do {
            switch try await product.purchase() {
            case .success(let result):
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await refresh()
                } else {
                    message = L("구매를 확인하지 못했어요. 잠시 후 다시 시도해 주세요.")
                }
            case .pending:
                message = L("구매 승인을 기다리고 있어요.")
            default:
                break
            }
        } catch {
            message = L("구매하지 못했어요. 잠시 후 다시 시도해 주세요.")
        }
    }

    func restore() async {
        message = nil
        do {
            try await StoreKit.AppStore.sync()
            await refresh()
            if !isPremium { message = L("복원할 구독이 없어요.") }
        } catch {
            message = L("복원하지 못했어요. 잠시 후 다시 시도해 주세요.")
        }
    }
}
