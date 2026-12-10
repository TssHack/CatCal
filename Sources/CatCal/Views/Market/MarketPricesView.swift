import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct MarketPricesView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var marketStore: MarketPriceStore

    @State private var converterAmount: String = "100"
    @State private var selectedAssetId: String = "usdt"

    var body: some View {
        let lang = settings.language
        let selectedAsset = marketStore.assets.first(where: { $0.id == selectedAssetId }) ?? marketStore.assets.first
        let numericAmount = Double(converterAmount.replacingOccurrences(of: ",", with: ".")) ?? 0
        let convertedToman = numericAmount * (selectedAsset?.priceToman ?? 0)

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Hero Glass Banner with CatBlob
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(marketStore.isLive ? Color.green : Color.orange)
                                    .frame(width: 7, height: 7)
                                Text(
                                    marketStore.isLive
                                        ? (lang == .fa ? "نرخ زنده نوبیتکس" : "Live Nobitex Feed")
                                        : (lang == .fa ? "در حال دریافت..." : "Snapshot • Pull to refresh")
                                )
                                .font(.caption.weight(.heavy))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .liquidGlassPill(tint: CatCalPalette.butterCream)

                            Text(lang == .fa ? "تتر، طلا و بازار" : "USDT, Gold & Markets")
                                .font(.title3.weight(.black))

                            Text(lang == .fa ? "برای بروزرسانی لحظه‌ای به پایین بکشید" : "Pull down anytime for live rates")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        CatBlobView(
                            catColor: .butterCream,
                            expression: marketStore.isLive ? .excited : .neutral,
                            accessory: .crown
                        )
                        .frame(width: 72, height: 72)
                    }
                    .liquidGlassCard(tint: CatCalPalette.butterCream, cornerRadius: 24, padding: 16)

                    // Asset Price Cards
                    VStack(spacing: 12) {
                        ForEach(marketStore.assets) { asset in
                            HStack(spacing: 12) {
                                Image(systemName: asset.icon)
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(CatCalPalette.ink)
                                    .frame(width: 44, height: 44)
                                    .background(Color(hex: asset.tintHex).opacity(0.75), in: RoundedRectangle(cornerRadius: 14))

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(lang == .fa ? asset.nameFa : asset.nameEn)
                                        .font(.subheadline.weight(.bold))
                                    Text(asset.symbol)
                                        .font(.caption2.weight(.heavy))
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 3) {
                                    Text(MarketPriceStore.formatToman(asset.priceToman, lang: lang))
                                        .font(.headline.weight(.black))
                                        .contentTransition(.numericText())
                                    Text(lang == .fa ? "تومان" : "Toman")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .liquidGlassCard(tint: Color(hex: asset.tintHex), cornerRadius: 22, padding: 14)
                        }
                    }

                    // Quick Toman Converter
                    VStack(alignment: .leading, spacing: 12) {
                        Label(lang == .fa ? "مبدل سریع به تومان" : "Quick Toman Converter", systemImage: "arrow.left.arrow.right.circle.fill")
                            .font(.subheadline.weight(.black))

                        HStack(spacing: 10) {
                            TextField("100", text: $converterAmount)
                                .keyboardType(.decimalPad)
                                .font(.headline.weight(.bold))
                                .padding(10)
                                .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))

                            Picker("", selection: $selectedAssetId) {
                                ForEach(marketStore.assets.prefix(3)) { asset in
                                    Text(asset.symbol).tag(asset.id)
                                }
                            }
                            .pickerStyle(.menu)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .liquidGlassPill()
                        }

                        HStack {
                            Text(lang == .fa ? "معادل تقریبی:" : "Approx. Value:")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(MarketPriceStore.formatToman(convertedToman, lang: lang)) \(lang == .fa ? "تومان" : "IRT")")
                                .font(.title3.weight(.black))
                                .foregroundStyle(CatCalPalette.accentBlue)
                        }
                    }
                    .liquidGlassCard(tint: CatCalPalette.lime, cornerRadius: 24, padding: 16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 98)
            }
            .refreshable {
                await marketStore.refresh()
            }
        }
        .navigationTitle(lang == .fa ? "تتر، ارز و طلا" : "Markets & Gold")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await marketStore.refresh() }
                } label: {
                    if marketStore.isLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.subheadline.weight(.bold))
                            .padding(7)
                            .liquidGlassPill()
                    }
                }
            }
        }
        .task {
            if !marketStore.isLive {
                await marketStore.refresh()
            }
        }
    }
}
