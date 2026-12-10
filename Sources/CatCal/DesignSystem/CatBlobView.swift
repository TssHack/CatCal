import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum CatBlobColor: String, CaseIterable, Codable, Identifiable {
    case skyBlue
    case babyPink
    case lime
    case lilac
    case butterCream

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .skyBlue:     return CatCalPalette.skyBlue
        case .babyPink:    return CatCalPalette.babyPink
        case .lime:        return CatCalPalette.lime
        case .lilac:       return CatCalPalette.lilac
        case .butterCream: return CatCalPalette.butterCream
        }
    }

    func localizedName(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.skyBlue, .fa):     return "آبی آسمانی"
        case (.babyPink, .fa):    return "صورتی پاستلی"
        case (.lime, .fa):        return "سبز پاستلی"
        case (.lilac, .fa):       return "یاسی روشن"
        case (.butterCream, .fa): return "زرد کره‌ای"
        case (.skyBlue, .en):     return "Sky Blue"
        case (.babyPink, .en):    return "Baby Pink"
        case (.lime, .en):        return "Pastel Lime"
        case (.lilac, .en):       return "Soft Lilac"
        case (.butterCream, .en): return "Butter Cream"
        }
    }
}

enum CatBlobExpression: String, CaseIterable, Codable {
    case neutral
    case happy
    case excited
    case wink
    case sleepy
}

enum CatBlobAccessory: String, CaseIterable, Codable {
    case none
    case pinkBow
    case purpleBow
    case partyHat
    case crown
}

/// Signature Pastel Cat-Blob Mascot with breathing animation, cute eye blinks,
/// squishy spring boop, exploding pastel hearts/sparkles, and haptic feedback!
struct CatBlobView: View {
    var catColor: CatBlobColor = .skyBlue
    var expression: CatBlobExpression = .neutral
    var accessory: CatBlobAccessory = .none
    var showBlush: Bool = true
    var interactive: Bool = true
    var onBoop: (() -> Void)? = nil

    @State private var isBooped = false
    @State private var isBlinking = false
    @State private var breathing = false
    @State private var burstPhase = false
    @State private var burstVisible = false

    private let blinkTimer = Timer.publish(every: 4.2, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            // Exploding pastel hearts & sparkles on boop!
            if burstVisible {
                ForEach(0..<6, id: \.self) { i in
                    let angle = Double(i) * (Double.pi / 3.0) - 0.4
                    let dist: CGFloat = burstPhase ? 46 : 8
                    Image(systemName: i % 2 == 0 ? "heart.fill" : "sparkle")
                        .font(.system(size: i % 2 == 0 ? 11 : 12, weight: .bold))
                        .foregroundStyle(i % 2 == 0 ? CatCalPalette.pinkBow : Color(hex: 0xFFD166))
                        .offset(
                            x: cos(angle) * dist,
                            y: sin(angle) * dist - (burstPhase ? 12 : 0)
                        )
                        .scaleEffect(burstPhase ? 0.3 : 1.15)
                        .opacity(burstPhase ? 0.0 : 1.0)
                }
            }

            Canvas { ctx, size in
                let s = min(size.width, size.height) / 300.0
                ctx.translateBy(x: size.width / 2, y: size.height * 0.56)
                ctx.scaleBy(x: s, y: s)

                let stroke = StrokeStyle(lineWidth: 10.5, lineCap: .round, lineJoin: .round)
                let fill = catColor.color

                // 1. Stubby rounded tail behind body
                var tail = Path()
                tail.move(to: CGPoint(x: -92, y: 48))
                tail.addCurve(to: CGPoint(x: -124, y: 2), control1: CGPoint(x: -132, y: 45), control2: CGPoint(x: -148, y: 16))
                tail.addCurve(to: CGPoint(x: -84, y: 26), control1: CGPoint(x: -106, y: -8), control2: CGPoint(x: -88, y: 14))
                tail.closeSubpath()
                ctx.fill(tail, with: .color(fill))
                ctx.stroke(tail, with: .color(.black), style: stroke)

                // 2. Trapezoid loaf body + pointed ears + 3-toe scalloped feet
                var body = Path()
                body.move(to: CGPoint(x: -68, y: -96))
                body.addLine(to: CGPoint(x: -58, y: -144))
                body.addLine(to: CGPoint(x: -18, y: -114))
                body.addQuadCurve(to: CGPoint(x: 26, y: -113), control: CGPoint(x: 4, y: -119))
                body.addLine(to: CGPoint(x: 62, y: -146))
                body.addLine(to: CGPoint(x: 72, y: -92))
                body.addCurve(to: CGPoint(x: 98, y: 76), control1: CGPoint(x: 88, y: -58), control2: CGPoint(x: 96, y: 6))
                body.addCurve(to: CGPoint(x: 76, y: 92), control1: CGPoint(x: 98, y: 94), control2: CGPoint(x: 86, y: 102))
                body.addCurve(to: CGPoint(x: 49, y: 92), control1: CGPoint(x: 68, y: 103), control2: CGPoint(x: 56, y: 103))
                body.addCurve(to: CGPoint(x: 28, y: 84), control1: CGPoint(x: 41, y: 101), control2: CGPoint(x: 30, y: 98))
                body.addLine(to: CGPoint(x: -32, y: 84))
                body.addCurve(to: CGPoint(x: -53, y: 92), control1: CGPoint(x: -34, y: 98), control2: CGPoint(x: -45, y: 101))
                body.addCurve(to: CGPoint(x: -80, y: 92), control1: CGPoint(x: -60, y: 103), control2: CGPoint(x: -72, y: 103))
                body.addCurve(to: CGPoint(x: -100, y: 76), control1: CGPoint(x: -90, y: 102), control2: CGPoint(x: -102, y: 94))
                body.addCurve(to: CGPoint(x: -68, y: -96), control1: CGPoint(x: -96, y: 6), control2: CGPoint(x: -86, y: -56))
                body.closeSubpath()
                ctx.fill(body, with: .color(fill))
                ctx.stroke(body, with: .color(.black), style: stroke)

                // 3. Cheek fluff tufts
                var leftTuft = Path()
                leftTuft.move(to: CGPoint(x: -83, y: -42))
                leftTuft.addCurve(to: CGPoint(x: -84, y: -32), control1: CGPoint(x: -96, y: -46), control2: CGPoint(x: -96, y: -34))
                leftTuft.addCurve(to: CGPoint(x: -83, y: -20), control1: CGPoint(x: -96, y: -30), control2: CGPoint(x: -96, y: -18))
                ctx.stroke(leftTuft, with: .color(.black), style: StrokeStyle(lineWidth: 9.5, lineCap: .round, lineJoin: .round))

                var rightTuft = Path()
                rightTuft.move(to: CGPoint(x: 81, y: -46))
                rightTuft.addCurve(to: CGPoint(x: 83, y: -36), control1: CGPoint(x: 95, y: -50), control2: CGPoint(x: 95, y: -38))
                rightTuft.addCurve(to: CGPoint(x: 82, y: -24), control1: CGPoint(x: 96, y: -34), control2: CGPoint(x: 95, y: -22))
                ctx.stroke(rightTuft, with: .color(.black), style: StrokeStyle(lineWidth: 9.5, lineCap: .round, lineJoin: .round))

                // 4. Soft airbrush blush
                if showBlush {
                    let blushColor = Color(hex: 0xFF8FB1, alpha: 0.44)
                    ctx.fill(Path(ellipseIn: CGRect(x: -64, y: -44, width: 38, height: 22)), with: .color(blushColor))
                    ctx.fill(Path(ellipseIn: CGRect(x: 28, y: -44, width: 38, height: 22)), with: .color(blushColor))
                }

                // 5. Scalloped belly paws
                var leftPaw = Path()
                leftPaw.move(to: CGPoint(x: -60, y: 12))
                leftPaw.addCurve(to: CGPoint(x: -44, y: 34), control1: CGPoint(x: -62, y: 34), control2: CGPoint(x: -54, y: 42))
                leftPaw.addCurve(to: CGPoint(x: -26, y: 32), control1: CGPoint(x: -38, y: 42), control2: CGPoint(x: -30, y: 42))
                leftPaw.addCurve(to: CGPoint(x: -14, y: 14), control1: CGPoint(x: -20, y: 40), control2: CGPoint(x: -12, y: 34))
                ctx.stroke(leftPaw, with: .color(.black), style: StrokeStyle(lineWidth: 9.5, lineCap: .round, lineJoin: .round))

                var rightPaw = Path()
                rightPaw.move(to: CGPoint(x: 24, y: 14))
                rightPaw.addCurve(to: CGPoint(x: 38, y: 32), control1: CGPoint(x: 22, y: 34), control2: CGPoint(x: 32, y: 40))
                rightPaw.addCurve(to: CGPoint(x: 56, y: 34), control1: CGPoint(x: 42, y: 42), control2: CGPoint(x: 50, y: 42))
                rightPaw.addCurve(to: CGPoint(x: 70, y: 12), control1: CGPoint(x: 64, y: 42), control2: CGPoint(x: 72, y: 34))
                ctx.stroke(rightPaw, with: .color(.black), style: StrokeStyle(lineWidth: 9.5, lineCap: .round, lineJoin: .round))

                // 6. Compact Face (with periodic blink)
                drawFace(in: &ctx, blink: isBlinking)

                // 7. Accessories
                drawAccessory(in: &ctx)
            }
            .scaleEffect(
                x: isBooped ? 1.09 : (breathing ? 1.018 : 1.0),
                y: isBooped ? 0.90 : (breathing ? 0.985 : 1.0)
            )
        }
        .onAppear {
            guard interactive else { return }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                breathing = true
            }
        }
        .onReceive(blinkTimer) { _ in
            guard interactive, expression != .sleepy else { return }
            isBlinking = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                isBlinking = false
            }
        }
        .onTapGesture {
            guard interactive else { return }
            triggerBoop()
        }
    }

    private func drawFace(in ctx: inout GraphicsContext, blink: Bool) {
        let effectiveExpr: CatBlobExpression = blink ? .sleepy : expression
        switch effectiveExpr {
        case .neutral:
            ctx.fill(Path(ellipseIn: CGRect(x: -40, y: -62, width: 12, height: 12)), with: .color(.black))
            ctx.fill(Path(ellipseIn: CGRect(x: 28, y: -62, width: 12, height: 12)), with: .color(.black))
            drawCatMouth(in: &ctx, yOffset: -50)

        case .happy:
            ctx.fill(Path(ellipseIn: CGRect(x: -40, y: -70, width: 12, height: 12)), with: .color(.black))
            ctx.fill(Path(ellipseIn: CGRect(x: 28, y: -70, width: 12, height: 12)), with: .color(.black))
            var mouth = Path()
            mouth.move(to: CGPoint(x: -34, y: -50))
            mouth.addLine(to: CGPoint(x: 34, y: -50))
            mouth.addCurve(to: CGPoint(x: -34, y: -50), control1: CGPoint(x: 30, y: -22), control2: CGPoint(x: -30, y: -22))
            mouth.closeSubpath()
            ctx.fill(mouth, with: .color(Color(hex: 0x5A1E28)))
            ctx.stroke(mouth, with: .color(.black), style: StrokeStyle(lineWidth: 7.5, lineJoin: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: -16, y: -42, width: 32, height: 14)), with: .color(Color(hex: 0xF29CB0)))

        case .excited:
            ctx.fill(Path(ellipseIn: CGRect(x: -42, y: -64, width: 12, height: 12)), with: .color(.black))
            ctx.fill(Path(ellipseIn: CGRect(x: 30, y: -68, width: 12, height: 12)), with: .color(.black))
            drawCatMouth(in: &ctx, yOffset: -54)
            var tongue = Path()
            tongue.move(to: CGPoint(x: -10, y: -48))
            tongue.addCurve(to: CGPoint(x: 10, y: -48), control1: CGPoint(x: -12, y: -18), control2: CGPoint(x: 12, y: -18))
            tongue.closeSubpath()
            ctx.fill(tongue, with: .color(Color(hex: 0xF4A2B2)))
            ctx.stroke(tongue, with: .color(.black), style: StrokeStyle(lineWidth: 7.5, lineJoin: .round))

        case .wink:
            ctx.fill(Path(ellipseIn: CGRect(x: -40, y: -62, width: 12, height: 12)), with: .color(.black))
            var wink = Path()
            wink.move(to: CGPoint(x: 22, y: -56))
            wink.addQuadCurve(to: CGPoint(x: 42, y: -56), control: CGPoint(x: 32, y: -66))
            ctx.stroke(wink, with: .color(.black), style: StrokeStyle(lineWidth: 7.5, lineCap: .round))
            drawCatMouth(in: &ctx, yOffset: -50)

        case .sleepy:
            var lEye = Path()
            lEye.move(to: CGPoint(x: -42, y: -56))
            lEye.addQuadCurve(to: CGPoint(x: -24, y: -56), control: CGPoint(x: -33, y: -49))
            var rEye = Path()
            rEye.move(to: CGPoint(x: 24, y: -56))
            rEye.addQuadCurve(to: CGPoint(x: 42, y: -56), control: CGPoint(x: 33, y: -49))
            ctx.stroke(lEye, with: .color(.black), style: StrokeStyle(lineWidth: 7.0, lineCap: .round))
            ctx.stroke(rEye, with: .color(.black), style: StrokeStyle(lineWidth: 7.0, lineCap: .round))
            drawCatMouth(in: &ctx, yOffset: -48)
        }
    }

    private func drawCatMouth(in ctx: inout GraphicsContext, yOffset: CGFloat) {
        var mouth = Path()
        mouth.move(to: CGPoint(x: -11, y: yOffset))
        mouth.addQuadCurve(to: CGPoint(x: 0, y: yOffset), control: CGPoint(x: -5, y: yOffset + 8))
        mouth.addQuadCurve(to: CGPoint(x: 11, y: yOffset), control: CGPoint(x: 5, y: yOffset + 8))
        ctx.stroke(mouth, with: .color(.black), style: StrokeStyle(lineWidth: 7.5, lineCap: .round))
        ctx.fill(Path(ellipseIn: CGRect(x: -4, y: yOffset - 6, width: 8, height: 7)), with: .color(.black))
    }

    private func drawAccessory(in ctx: inout GraphicsContext) {
        switch accessory {
        case .none:
            break
        case .pinkBow:
            var c = ctx
            c.translateBy(x: 54, y: -110)
            c.rotate(by: .degrees(22))
            c.fill(Path(ellipseIn: CGRect(x: -32, y: -15, width: 32, height: 22)), with: .color(CatCalPalette.pinkBow))
            c.fill(Path(ellipseIn: CGRect(x: 0, y: -15, width: 32, height: 22)), with: .color(CatCalPalette.pinkBow))
            c.fill(Path(ellipseIn: CGRect(x: -8, y: -10, width: 16, height: 16)), with: .color(Color(hex: 0xFFA3C4)))

        case .purpleBow:
            var c = ctx
            c.translateBy(x: 2, y: -116)
            c.rotate(by: .degrees(-4))
            c.fill(Path(ellipseIn: CGRect(x: -34, y: -13, width: 34, height: 24)), with: .color(CatCalPalette.purpleBow))
            c.fill(Path(ellipseIn: CGRect(x: 0, y: -13, width: 34, height: 24)), with: .color(CatCalPalette.purpleBow))
            c.fill(Path(ellipseIn: CGRect(x: -8, y: -9, width: 16, height: 16)), with: .color(Color(hex: 0xA594DE)))

        case .partyHat:
            var c = ctx
            c.translateBy(x: 4, y: -120)
            c.rotate(by: .degrees(-10))
            var cone = Path()
            cone.move(to: CGPoint(x: -28, y: 0))
            cone.addLine(to: CGPoint(x: 0, y: -64))
            cone.addLine(to: CGPoint(x: 28, y: 0))
            cone.closeSubpath()
            c.fill(cone, with: .color(CatCalPalette.babyPink))
            c.stroke(cone, with: .color(.black), style: StrokeStyle(lineWidth: 8.5, lineJoin: .round))
            c.fill(Path(ellipseIn: CGRect(x: -10, y: -74, width: 20, height: 20)), with: .color(Color(hex: 0xFFD166)))
            c.stroke(Path(ellipseIn: CGRect(x: -10, y: -74, width: 20, height: 20)), with: .color(.black), style: StrokeStyle(lineWidth: 7))

        case .crown:
            var crown = Path()
            crown.move(to: CGPoint(x: -30, y: -120))
            crown.addLine(to: CGPoint(x: -35, y: -158))
            crown.addLine(to: CGPoint(x: -12, y: -138))
            crown.addLine(to: CGPoint(x: 2, y: -166))
            crown.addLine(to: CGPoint(x: 16, y: -138))
            crown.addLine(to: CGPoint(x: 38, y: -158))
            crown.addLine(to: CGPoint(x: 32, y: -120))
            crown.closeSubpath()
            ctx.fill(crown, with: .color(Color(hex: 0xFFE066)))
            ctx.stroke(crown, with: .color(.black), style: StrokeStyle(lineWidth: 8.5, lineJoin: .round))
        }
    }

    private func triggerBoop() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        onBoop?()

        burstVisible = true
        burstPhase = false
        withAnimation(.easeOut(duration: 0.52)) {
            burstPhase = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            burstVisible = false
            burstPhase = false
        }

        withAnimation(.spring(response: 0.20, dampingFraction: 0.42)) {
            isBooped = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.48)) {
                isBooped = false
            }
        }
    }
}
