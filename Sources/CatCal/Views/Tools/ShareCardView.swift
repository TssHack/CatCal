import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ShareCardView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var caption: String = "تولدت مبارک! 🎂"
    @State private var subNote: String = "با عشق از طرف من"
    @State private var catColor: CatBlobColor = .skyBlue
    @State private var expression: CatBlobExpression = .excited
    @State private var accessory: CatBlobAccessory = .partyHat
    @State private var renderedImage: UIImage? = nil

    private let presetsFa = [
        "تولدت مبارک! 🎂",
        "عید نوروز مبارک 🌸",
        "شب یلدا مبارک 🍉",
        "کریسمس مبارک 🎄",
        "minor setback, ill be ok 👍"
    ]

    var body: some View {
        let lang = settings.language

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Live 1:1 Shareable Pastel Cat-Blob Card
                    cardCanvas
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1.5)
                        )
                        .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)

                    // Controls
                    VStack(alignment: .leading, spacing: 12) {
                        TextField(lang == .fa ? "متن اصلی کارت..." : "Card caption...", text: $caption)
                            .font(.body.weight(.bold))
                            .padding(10)
                            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(presetsFa, id: \.self) { p in
                                    Button(p) {
                                        caption = p
                                    }
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .liquidGlassPill()
                                }
                            }
                        }

                        TextField(lang == .fa ? "امضا یا یادداشت پایین..." : "Signature / note...", text: $subNote)
                            .font(.subheadline)
                            .padding(10)
                            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))

                        // Cat Color Swatches
                        HStack(spacing: 12) {
                            ForEach(CatBlobColor.allCases) { c in
                                Circle()
                                    .fill(c.color)
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().strokeBorder(Color.primary, lineWidth: catColor == c ? 3 : 1))
                                    .onTapGesture {
                                        withAnimation(.spring(response: 0.25)) { catColor = c }
                                    }
                            }
                        }

                        Picker("", selection: $accessory) {
                            Text(lang == .fa ? "ساده" : "None").tag(CatBlobAccessory.none)
                            Text(lang == .fa ? "پاپیون" : "Bow").tag(CatBlobAccessory.pinkBow)
                            Text(lang == .fa ? "کلاه جشن" : "Party").tag(CatBlobAccessory.partyHat)
                            Text(lang == .fa ? "تاج" : "Crown").tag(CatBlobAccessory.crown)
                        }
                        .pickerStyle(.segmented)

                        // Native iOS Share Button
                        if let uiImg = renderedImage {
                            ShareLink(
                                item: Image(uiImage: uiImg),
                                preview: SharePreview(caption, image: Image(uiImage: uiImg))
                            ) {
                                Label(lang == .fa ? "اشتراک‌گذاری کارت (تلگرام / اینستاگرام)" : "Share Card Image", systemImage: "square.and.arrow.up.fill")
                                    .font(.subheadline.weight(.heavy))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .liquidGlassPill(tint: CatCalPalette.skyBlue)
                            }
                        }
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 16)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "کارت تبریک گربه‌ای" : "Cat Card Studio")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { updateRenderedImage() }
        .onChange(of: caption) { _, _ in updateRenderedImage() }
        .onChange(of: subNote) { _, _ in updateRenderedImage() }
        .onChange(of: catColor) { _, _ in updateRenderedImage() }
        .onChange(of: accessory) { _, _ in updateRenderedImage() }
    }

    private var cardCanvas: some View {
        VStack(spacing: 14) {
            Text(caption)
                .font(.title2.weight(.black))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)

            CatBlobView(
                catColor: catColor,
                expression: expression,
                accessory: accessory,
                interactive: false
            )
            .frame(width: 170, height: 170)

            if !subNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(subNote)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color(hex: 0x6B7280))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 310)
        .background(Color.white)
    }

    @MainActor
    private func updateRenderedImage() {
        #if canImport(UIKit)
        let renderer = ImageRenderer(content: cardCanvas.frame(width: 360, height: 360))
        renderer.scale = 3.0 // 1080x1080 crisp export!
        renderedImage = renderer.uiImage
        #endif
    }
}
