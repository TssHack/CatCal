import SwiftUI

enum CatCalPalette {
    static let ink         = Color(hex: 0x111111)
    static let muted       = Color(hex: 0x6B7280)
    static let skyBlue     = Color(hex: 0xB5DAFF)
    static let babyPink    = Color(hex: 0xFFE2EC)
    static let lime        = Color(hex: 0xE2F8B8)
    static let lilac       = Color(hex: 0xF5ECFF)
    static let butterCream = Color(hex: 0xFFF5D6)

    static let pinkBow     = Color(hex: 0xFFB6D0)
    static let purpleBow   = Color(hex: 0xB8A9E8)
    static let holidayRed  = Color(hex: 0xE03131)
    static let accentBlue  = Color(hex: 0x3B82F6)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

/// Soft pastel ambient background that makes Liquid Glass surfaces glow with depth
struct PastelGlassBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            (colorScheme == .dark ? Color(hex: 0x0F1117) : Color(hex: 0xF7F9FC))
                .ignoresSafeArea()

            GeometryReader { geo in
                ZStack {
                    Circle()
                        .fill(CatCalPalette.skyBlue.opacity(colorScheme == .dark ? 0.22 : 0.55))
                        .frame(width: geo.size.width * 0.85)
                        .blur(radius: 72)
                        .offset(x: -geo.size.width * 0.25, y: -geo.size.height * 0.14)

                    Circle()
                        .fill(CatCalPalette.babyPink.opacity(colorScheme == .dark ? 0.18 : 0.52))
                        .frame(width: geo.size.width * 0.78)
                        .blur(radius: 78)
                        .offset(x: geo.size.width * 0.34, y: geo.size.height * 0.18)

                    Circle()
                        .fill(CatCalPalette.lilac.opacity(colorScheme == .dark ? 0.16 : 0.58))
                        .frame(width: geo.size.width * 0.72)
                        .blur(radius: 75)
                        .offset(x: -geo.size.width * 0.18, y: geo.size.height * 0.55)

                    Circle()
                        .fill(CatCalPalette.lime.opacity(colorScheme == .dark ? 0.12 : 0.36))
                        .frame(width: geo.size.width * 0.55)
                        .blur(radius: 70)
                        .offset(x: geo.size.width * 0.28, y: geo.size.height * 0.72)
                }
            }
            .ignoresSafeArea()
        }
    }
}

/// Adaptive Liquid Glass Card (native iOS 26 .glassEffect when built with iOS 26 SDK,
/// falling back gracefully to luminous frosted glass on iOS 17/18)
struct LiquidGlassCardModifier: ViewModifier {
    var tint: Color = .clear
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content
                .padding(padding)
                .glassEffect(.regular.tint(tint.opacity(0.18)), in: shape)
        } else {
            fallbackGlass(content: content, shape: shape)
        }
        #else
        fallbackGlass(content: content, shape: shape)
        #endif
    }

    @ViewBuilder
    private func fallbackGlass(content: Content, shape: RoundedRectangle) -> some View {
        content
            .padding(padding)
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    if tint != .clear {
                        shape.fill(tint.opacity(0.18))
                    }
                    // Specular Liquid Glass rim highlight
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.75),
                                Color.white.opacity(0.18),
                                Color.white.opacity(0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
                }
                .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 6)
            }
    }
}

struct LiquidGlassPillModifier: ViewModifier {
    var tint: Color = .clear

    func body(content: Content) -> some View {
        let shape = Capsule()
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content
                .glassEffect(.regular.tint(tint.opacity(0.22)).interactive(), in: shape)
        } else {
            fallbackPill(content: content, shape: shape)
        }
        #else
        fallbackPill(content: content, shape: shape)
        #endif
    }

    @ViewBuilder
    private func fallbackPill(content: Content, shape: Capsule) -> some View {
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    if tint != .clear {
                        shape.fill(tint.opacity(0.24))
                    }
                    shape.strokeBorder(Color.white.opacity(0.65), lineWidth: 1.1)
                }
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
            }
    }
}

extension View {
    func liquidGlassCard(
        tint: Color = .clear,
        cornerRadius: CGFloat = 24,
        padding: CGFloat = 16
    ) -> some View {
        modifier(LiquidGlassCardModifier(tint: tint, cornerRadius: cornerRadius, padding: padding))
    }

    func liquidGlassPill(tint: Color = .clear) -> some View {
        modifier(LiquidGlassPillModifier(tint: tint))
    }
}
