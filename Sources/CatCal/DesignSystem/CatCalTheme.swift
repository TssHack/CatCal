import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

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
    static let holidayRed  = Color(hex: 0xFF3B30)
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

/// Native Apple System Light / Dark Background + Optional User-Customizable Subtle Color Glow
struct PastelGlassBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var settings: AppSettings
    @State private var drift = false

    var body: some View {
        ZStack {
            #if canImport(UIKit)
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
            #else
            Color(colorScheme == .dark ? .black : .white)
                .ignoresSafeArea()
            #endif

            // Only show ambient color aura when user selects a custom color effect
            if let customTint = settings.ambientAccent.tintColor {
                GeometryReader { geo in
                    ZStack {
                        Circle()
                            .fill(customTint.opacity(colorScheme == .dark ? 0.22 : 0.42))
                            .frame(width: geo.size.width * 0.85)
                            .blur(radius: 84)
                            .offset(
                                x: drift ? -geo.size.width * 0.14 : -geo.size.width * 0.30,
                                y: drift ? -geo.size.height * 0.06 : -geo.size.height * 0.16
                            )

                        Circle()
                            .fill(customTint.opacity(colorScheme == .dark ? 0.14 : 0.28))
                            .frame(width: geo.size.width * 0.72)
                            .blur(radius: 86)
                            .offset(
                                x: drift ? geo.size.width * 0.22 : geo.size.width * 0.36,
                                y: drift ? geo.size.height * 0.42 : geo.size.height * 0.26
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

            SeasonalParticlesView(mode: settings.seasonalEffect)
        }
    }
}

/// Native Apple Dark/Light Adaptive Liquid Glass Card
/// Uses real iOS 26 `.glassEffect` without forcing static pastel fills!
struct LiquidGlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var settings: AppSettings

    var tint: Color = .clear
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 16
    var interactive: Bool = false

    private var effectiveTint: Color {
        // Respect pure Apple system mode: only tint subtly when user picks a color effect
        if settings.ambientAccent == .pureApple {
            return .clear
        }
        return tint == .clear ? .clear : tint
    }

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if interactive {
                content
                    .padding(padding)
                    .glassEffect(
                        effectiveTint == .clear
                            ? .regular.interactive()
                            : .regular.tint(effectiveTint.opacity(colorScheme == .dark ? 0.14 : 0.18)).interactive(),
                        in: shape
                    )
            } else {
                content
                    .padding(padding)
                    .glassEffect(
                        effectiveTint == .clear
                            ? .regular
                            : .regular.tint(effectiveTint.opacity(colorScheme == .dark ? 0.12 : 0.16)),
                        in: shape
                    )
            }
        } else {
            fallbackCard(content: content, shape: shape)
        }
        #else
        fallbackCard(content: content, shape: shape)
        #endif
    }

    @ViewBuilder
    private func fallbackCard(content: Content, shape: RoundedRectangle) -> some View {
        content
            .padding(padding)
            .background {
                ZStack {
                    #if canImport(UIKit)
                    shape.fill(Color(uiColor: .secondarySystemGroupedBackground))
                    #else
                    shape.fill(.regularMaterial)
                    #endif
                    if effectiveTint != .clear {
                        shape.fill(effectiveTint.opacity(colorScheme == .dark ? 0.10 : 0.14))
                    }
                    shape.strokeBorder(
                        colorScheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.06),
                        lineWidth: 0.8
                    )
                }
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.28 : 0.05), radius: 10, x: 0, y: 4)
            }
    }
}

struct LiquidGlassPillModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var tint: Color = .clear

    func body(content: Content) -> some View {
        let shape = Capsule()
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    tint == .clear
                        ? .regular.interactive()
                        : .regular.tint(tint.opacity(colorScheme == .dark ? 0.22 : 0.24)).interactive(),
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
                    shape.fill(.thinMaterial)
                    if tint != .clear {
                        shape.fill(tint.opacity(0.20))
                    }
                    shape.strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.8)
                }
            }
    }
}

/// Tactile bouncy spring press effect for interactive Glass Cards
struct GlassCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.24, dampingFraction: 0.65), value: configuration.isPressed)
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
