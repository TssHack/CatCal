import SwiftUI

enum SeasonalEffectMode: String, CaseIterable, Codable, Identifiable {
    case auto
    case spring
    case summer
    case autumn
    case winter
    case off

    var id: String { rawValue }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.auto, .fa):   return "خودکار (فصل)"
        case (.spring, .fa): return "بهار 🌸"
        case (.summer, .fa): return "تابستان 🍃"
        case (.autumn, .fa): return "پاییز 🍁"
        case (.winter, .fa): return "زمستان ❄️"
        case (.off, .fa):    return "خاموش"
        case (.auto, .en):   return "Auto"
        case (.spring, .en): return "Spring 🌸"
        case (.summer, .en): return "Summer 🍃"
        case (.autumn, .en): return "Autumn 🍁"
        case (.winter, .en): return "Winter ❄️"
        case (.off, .en):    return "Off"
        }
    }

    static func currentJalaliSeason(date: Date = Date()) -> SeasonalEffectMode {
        let month = JalaliCalendarEngine.jalaliComponents(from: date).month
        switch month {
        case 1...3:  return .spring
        case 4...6:  return .summer
        case 7...9:  return .autumn
        default:     return .winter
        }
    }
}

/// 60fps Lightweight Seasonal Falling Particles (Blossoms, Green Leaves, Autumn Leaves, Snowflakes)
struct SeasonalParticlesView: View {
    let mode: SeasonalEffectMode
    @Environment(\.colorScheme) private var colorScheme

    private struct ParticleSpec {
        let xSeed: Double
        let ySeed: Double
        let speed: Double
        let swayAmp: Double
        let swayFreq: Double
        let size: Double
        let spinSpeed: Double
        let colorIndex: Int
    }

    private let particles: [ParticleSpec] = (0..<24).map { i in
        let d = Double(i)
        return ParticleSpec(
            xSeed: (d * 0.37).truncatingRemainder(dividingBy: 1.0),
            ySeed: (d * 0.61).truncatingRemainder(dividingBy: 1.0),
            speed: 22.0 + (d.truncatingRemainder(dividingBy: 5.0)) * 7.5,
            swayAmp: 12.0 + (d.truncatingRemainder(dividingBy: 4.0)) * 6.0,
            swayFreq: 0.7 + (d.truncatingRemainder(dividingBy: 3.0)) * 0.35,
            size: 5.5 + (d.truncatingRemainder(dividingBy: 4.0)) * 2.2,
            spinSpeed: (i % 2 == 0 ? 1.0 : -1.0) * (0.6 + (d.truncatingRemainder(dividingBy: 3.0)) * 0.4),
            colorIndex: i % 3
        )
    }

    var body: some View {
        let resolved: SeasonalEffectMode = (mode == .auto) ? SeasonalEffectMode.currentJalaliSeason() : mode
        if resolved == .off {
            EmptyView()
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    guard size.width > 0, size.height > 0 else { return }
                    let h = size.height + 40.0

                    for p in particles {
                        let rawY = (p.ySeed * h + t * p.speed).truncatingRemainder(dividingBy: h) - 20.0
                        let x = p.xSeed * size.width + sin(t * p.swayFreq + p.ySeed * 10.0) * p.swayAmp
                        let angle = Angle(radians: t * p.spinSpeed + p.xSeed * 6.28)

                        var sub = ctx
                        sub.translateBy(x: x, y: rawY)
                        sub.rotate(by: angle)

                        drawParticle(in: &sub, season: resolved, spec: p)
                    }
                }
            }
            .allowsHitTesting(false)
            .ignoresSafeArea()
        }
    }

    private func drawParticle(in ctx: inout GraphicsContext, season: SeasonalEffectMode, spec: ParticleSpec) {
        let s = spec.size
        let alpha: Double = colorScheme == .dark ? 0.42 : 0.55

        switch season {
        case .winter:
            // Soft snowflake crystal
            let col = colorScheme == .dark
                ? Color.white.opacity(0.50)
                : Color(hex: 0x7CC0FF, alpha: 0.62)
            ctx.fill(Path(ellipseIn: CGRect(x: -s * 0.5, y: -s * 0.5, width: s, height: s)), with: .color(col))
            ctx.fill(Path(ellipseIn: CGRect(x: -s * 0.25, y: -s * 0.25, width: s * 0.5, height: s * 0.5)), with: .color(Color.white.opacity(0.85)))

        case .autumn:
            // Tumbling warm autumn leaf (amber, rust, gold)
            let palette: [Color] = [
                Color(hex: 0xE86A33, alpha: alpha),
                Color(hex: 0xD94826, alpha: alpha),
                Color(hex: 0xF2A922, alpha: alpha)
            ]
            var leaf = Path()
            leaf.move(to: CGPoint(x: 0, y: -s))
            leaf.addQuadCurve(to: CGPoint(x: 0, y: s), control: CGPoint(x: s * 1.05, y: 0))
            leaf.addQuadCurve(to: CGPoint(x: 0, y: -s), control: CGPoint(x: -s * 1.05, y: 0))
            ctx.fill(leaf, with: .color(palette[spec.colorIndex]))

        case .spring:
            // Cherry blossom petal
            let palette: [Color] = [
                Color(hex: 0xFFB6D0, alpha: alpha + 0.12),
                Color(hex: 0xFFD6E5, alpha: alpha + 0.12),
                Color(hex: 0xFF94BA, alpha: alpha)
            ]
            var petal = Path()
            petal.move(to: CGPoint(x: 0, y: -s * 0.9))
            petal.addCurve(to: CGPoint(x: 0, y: s * 0.9), control1: CGPoint(x: s * 0.95, y: -s * 0.3), control2: CGPoint(x: s * 0.7, y: s * 0.7))
            petal.addCurve(to: CGPoint(x: 0, y: -s * 0.9), control1: CGPoint(x: -s * 0.7, y: s * 0.7), control2: CGPoint(x: -s * 0.95, y: -s * 0.3))
            ctx.fill(petal, with: .color(palette[spec.colorIndex]))

        case .summer:
            // Fresh green leaf + warm sun glints
            let palette: [Color] = [
                Color(hex: 0x52B788, alpha: alpha),
                Color(hex: 0x74C69D, alpha: alpha),
                Color(hex: 0xFFD166, alpha: alpha)
            ]
            if spec.colorIndex == 2 {
                ctx.fill(Path(ellipseIn: CGRect(x: -s * 0.4, y: -s * 0.4, width: s * 0.8, height: s * 0.8)), with: .color(palette[2]))
            } else {
                var leaf = Path()
                leaf.move(to: CGPoint(x: 0, y: -s))
                leaf.addQuadCurve(to: CGPoint(x: 0, y: s), control: CGPoint(x: s * 0.85, y: 0))
                leaf.addQuadCurve(to: CGPoint(x: 0, y: -s), control: CGPoint(x: -s * 0.85, y: 0))
                ctx.fill(leaf, with: .color(palette[spec.colorIndex]))
            }

        case .auto, .off:
            break
        }
    }
}
