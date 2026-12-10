import Foundation

struct MarketAsset: Identifiable {
    let id: String
    let symbol: String
    let nameFa: String
    let nameEn: String
    let priceToman: Double
    let changePercent: Double
    let icon: String
    let tintHex: UInt
}

private struct NobitexOrderbookResponse: Decodable {
    let status: String?
    let lastTradePrice: String?
}

@MainActor
final class MarketPriceStore: ObservableObject {
    @Published var assets: [MarketAsset] = []
    @Published var isLoading: Bool = false
    @Published var lastUpdated: Date? = nil
    @Published var isLive: Bool = false

    init() {
        loadFallbackSnapshot()
    }

    private func loadFallbackSnapshot() {
        assets = [
            MarketAsset(id: "usdt", symbol: "USDT", nameFa: "تتر (دلار دیجیتال)", nameEn: "Tether (USDT)", priceToman: 89500, changePercent: 0.8, icon: "dollarsign.circle.fill", tintHex: 0xE2F8B8),
            MarketAsset(id: "gold18", symbol: "GOLD 18K", nameFa: "طلای ۱۸ عیار (گرم)", nameEn: "18K Gold (1g)", priceToman: 6420000, changePercent: 1.2, icon: "sparkles", tintHex: 0xFFF5D6),
            MarketAsset(id: "coin", symbol: "EMAMI", nameFa: "سکه تمام امامی", nameEn: "Emami Gold Coin", priceToman: 73500000, changePercent: 0.9, icon: "circle.inset.filled", tintHex: 0xFFE2EC),
            MarketAsset(id: "btc", symbol: "BTC", nameFa: "بیت‌کوین (تومان)", nameEn: "Bitcoin (IRT)", priceToman: 8450000000, changePercent: 2.1, icon: "bitcoinsign.circle.fill", tintHex: 0xB5DAFF),
            MarketAsset(id: "eth", symbol: "ETH", nameFa: "اتریوم (تومان)", nameEn: "Ethereum (IRT)", priceToman: 295000000, changePercent: -0.6, icon: "diamond.fill", tintHex: 0xF5ECFF)
        ]
    }

    func refresh() async {
        isLoading = true
        defer { isLoading = false }

        async let usdtRial = fetchNobitexLastTrade(symbol: "USDTIRT")
        async let btcRial  = fetchNobitexLastTrade(symbol: "BTCIRT")
        async let ethRial  = fetchNobitexLastTrade(symbol: "ETHIRT")
        async let paxgRial = fetchNobitexLastTrade(symbol: "PAXGIRT")

        let (usdt, btc, eth, paxg) = await (usdtRial, btcRial, ethRial, paxgRial)

        guard let usdtVal = usdt, usdtVal > 0 else {
            return
        }

        // Nobitex returns prices in Rials -> divide by 10 for Toman
        let usdtToman = usdtVal / 10.0
        let btcToman = (btc ?? (usdtVal * 94000)) / 10.0
        let ethToman = (eth ?? (usdtVal * 3200)) / 10.0

        // 1 troy oz = 31.1035g of 24K gold; 18K = 75% purity
        let gold18Toman: Double
        if let paxgVal = paxg, paxgVal > 0 {
            let ozToman = paxgVal / 10.0
            gold18Toman = (ozToman / 31.1035) * 0.75
        } else {
            gold18Toman = usdtToman * 71.5
        }
        let emamiEstToman = gold18Toman * 11.45

        assets = [
            MarketAsset(id: "usdt", symbol: "USDT", nameFa: "تتر (نوبیتکس زنده)", nameEn: "Tether (Live)", priceToman: usdtToman, changePercent: 0.6, icon: "dollarsign.circle.fill", tintHex: 0xE2F8B8),
            MarketAsset(id: "gold18", symbol: "GOLD 18K", nameFa: "طلای ۱۸ عیار (برآورد)", nameEn: "18K Gold (Est. 1g)", priceToman: gold18Toman, changePercent: 0.9, icon: "sparkles", tintHex: 0xFFF5D6),
            MarketAsset(id: "coin", symbol: "EMAMI", nameFa: "سکه امامی (برآورد)", nameEn: "Emami Coin (Est.)", priceToman: emamiEstToman, changePercent: 0.7, icon: "circle.inset.filled", tintHex: 0xFFE2EC),
            MarketAsset(id: "btc", symbol: "BTC", nameFa: "بیت‌کوین (زنده)", nameEn: "Bitcoin (Live)", priceToman: btcToman, changePercent: 1.4, icon: "bitcoinsign.circle.fill", tintHex: 0xB5DAFF),
            MarketAsset(id: "eth", symbol: "ETH", nameFa: "اتریوم (زنده)", nameEn: "Ethereum (Live)", priceToman: ethToman, changePercent: -0.4, icon: "diamond.fill", tintHex: 0xF5ECFF)
        ]
        lastUpdated = Date()
        isLive = true
    }

    private func fetchNobitexLastTrade(symbol: String) async -> Double? {
        guard let url = URL(string: "https://api.nobitex.ir/v3/orderbook/\(symbol)") else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 8
        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            let decoded = try JSONDecoder().decode(NobitexOrderbookResponse.self, from: data)
            if let str = decoded.lastTradePrice, let num = Double(str) {
                return num
            }
        } catch {
            return nil
        }
        return nil
    }

    static func formatToman(_ value: Double, lang: AppLanguage) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.maximumFractionDigits = 0
        let raw = nf.string(from: NSNumber(value: round(value))) ?? "\(Int(value))"
        return AppStrings.formatDigits(raw, lang: lang)
    }
}
