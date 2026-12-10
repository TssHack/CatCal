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
    static let accentBlue  = Color(hex: 0x007AFF)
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

/// Continuously drifting pastel ambient aurora behind Liquid Glass surfaces
/// so real iOS 26 Liquid Glass refraction subtly shimmers with living color!
struct PastelGlassBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var drift = false

    var body: some View {
        ZStack {
            (colorScheme == .dark ? Color(hex: 0x0B0E14) : Color(hex: 0xF5F8FD))
                .ignoresSafeArea()

            GeometryReader { geo in
                ZStack {
                    Circle()
                        .fill(CatCalPalette.skyBlue.opacity(colorScheme == .dark ? 0.28 : 0.62))
                        .frame(width: geo.size.width * 0.9)
                        .blur(radius: 72)
                        .offset(
                            x: drift ? -geo.size.width * 0.14 : -geo.size.width * 0.30,
                            y: drift ? -geo.size.height * 0.08 : -geo.size.height * 0.18
                        )

                    Circle()
                        .fill(CatCalPalette.babyPink.opacity(colorScheme == .dark ? 0.22 : 0.58))
                        .frame(width: geo.size.width * 0.82)
                        .blur(radius: 76)
                        .offset(
                            x: drift ? geo.size.width * 0.24 : geo.size.width * 0.38,
                            y: drift ? geo.size.height * 0.24 : geo.size.height * 0.12
                        )

                    Circle()
                        .fill(CatCalPalette.lilac.opacity(colorScheme == .dark ? 0.20 : 0.62))
                        .frame(width: geo.size.width * 0.78)
                        .blur(radius: 74)
                        .offset(
                            x: drift ? -geo.size.width * 0.26 : -geo.size.width * 0.10,
                            y: drift ? geo.size.height * 0.48 : geo.size.height * 0.60
                        )

                    Circle()
                        .fill(CatCalPalette.lime.opacity(colorScheme == .dark ? 0.15 : 0.42))
                        .frame(width: geo.size.width * 0.60)
                        .blur(radius: 68)
                        .offset(
                            x: drift ? geo.size.width * 0.34 : geo.size.width * 0.18,
                            y: drift ? geo.size.height * 0.78 : geo.size.height * 0.66
                        )
                }
            }
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 9.0).repeatForever(autoreverses: true)) {
                    drift = true
                }
            }
        }
    }
}

/// Real iOS 26 Liquid Glass Card (.glassEffect) with graceful iOS 17/18 fallback
struct LiquidGlassCardModifier: ViewModifier {
    var tint: Color = .clear
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 16
    var interactive: Bool = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if interactive {
                content
                    .padding(padding)
                    .glassEffect(
                        tint == .clear
                            ? .regular.interactive()
                            : .regular.tint(tint.opacity(0.22)).interactive(),
                        in: shape
                    )
            } else {
                content
                    .padding(padding)
                    .glassEffect(
                        tint == .clear
                            ? .regular
                            : .regular.tint(tint.opacity(0.20)),
                        in: shape
                    )
            }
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
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.82),
                                Color.white.opacity(0.18),
                                Color.white.opacity(0.48)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.25
                    )
                }
                .shadow(color: Color.black.opacity(0.07), radius: 14, x: 0, y: 6)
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
                .glassEffect(
                    tint == .clear
                        ? .regular.interactive()
                        : .regular.tint(tint.opacity(0.25)).interactive(),
                    in: shape
                )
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
                    shape.strokeBorder(Color.white.opacity(0.70), lineWidth: 1.1)
                }
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 3)
            }
    }
}

/// Tactile bouncy spring press effect for interactive Glass Cards
struct GlassCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.955 : 1.0)
            .opacity(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.26, dampingFraction: 0.62), value: configuration.isPressed)
    }
}

extension View {
    func liquidGlassCard(
        tint: Color = .clear,
        cornerRadius: CGFloat = 24,
        padding: CGFloat = 16,
        interactive: Bool = false
    ) -> some View {
        modifier(LiquidGlassCardModifier(tint: tint, cornerRadius: cornerRadius, padding: padding, interactive: interactive))
    }

    func liquidGlassPill(tint: Color = .clear) -> some View {
        modifier(LiquidGlassPillModifier(tint: tint))
    }
}
