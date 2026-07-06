import SwiftUI

/// Visual theme for the disc. The wedge stays red in every theme; only the
/// surrounding chrome (background, well, ticks, digits) changes.
struct DiscTheme: Equatable {
    var background: Color
    var well: Color
    var wellStroke: Color
    var tick: Color
    var label: Color
    var digits: Color

    static let dark = DiscTheme(
        background: .black,
        well: Color(white: 0.05),
        wellStroke: Color(white: 0.11),
        tick: Color(white: 0.23),
        label: Color(white: 0.28),
        digits: .white
    )

    static let light = DiscTheme(
        background: .white,
        well: Color(white: 0.95),
        wellStroke: Color(white: 0.86),
        tick: Color(white: 0.55),
        label: Color(white: 0.50),
        digits: Color(white: 0.10)
    )
}

struct DiscView: View {
    @ObservedObject var model: TimerModel
    var theme: DiscTheme = .dark

    private let red = Color(red: 1.0, green: 0.27, blue: 0.23)   // #FF453A

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            let c = CGPoint(x: s / 2, y: s / 2)
            let baseR = s * 0.36   // 外圈刻度/数字锚定基准，不随小时环变化
            let maxRings = min(6, model.maxOuterRings)
            let ringStep = s * 0.026
            let ringInset = s * 0.020
            let ringBand = maxRings > 0 ? ringInset + CGFloat(maxRings) * ringStep : 0
            let r = baseR - ringBand   // 实际红盘半径：有小时环时向内收缩腾出空间

            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !model.running)) { timeline in
                let date = timeline.date
                let fraction = model.fraction(at: date)
                let rings = model.outerRings(at: date)
                let urgent = model.isUrgent(at: date)
                let pulseOpacity = pulseOpacity(for: date, active: urgent && model.running)

                ZStack {
                    theme.background

                    Canvas(opaque: true, colorMode: .nonLinear, rendersAsynchronously: true) { ctx, size in
                        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(theme.background))

                        let discRect = CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)
                        ctx.fill(Path(ellipseIn: discRect), with: .color(theme.well))
                        ctx.stroke(Path(ellipseIn: discRect), with: .color(theme.wellStroke), lineWidth: 1)
                        ticks(in: ctx, c: c, r: baseR, s: s)

                        if fraction > 0 {
                            var path = Path()
                            path.move(to: c)
                            path.addArc(
                                center: c,
                                radius: r,
                                startAngle: .degrees(-90),
                                endAngle: .degrees(-90 + Double(fraction) * 360),
                                clockwise: false
                            )
                            path.closeSubpath()
                            ctx.fill(path, with: .color(red.opacity(pulseOpacity)))
                        }

                        // 时钟模式且 > 60 分钟：每个整点小时用一圈红色外环表示。
                        if maxRings > 0 && rings > 0 {
                            let lw = ringStep * 0.5
                            for i in 0..<min(rings, maxRings) {
                                let rr = r + ringInset + (CGFloat(i) + 0.5) * ringStep
                                let rect = CGRect(x: c.x - rr, y: c.y - rr, width: 2 * rr, height: 2 * rr)
                                ctx.stroke(Path(ellipseIn: rect), with: .color(red.opacity(0.9)), lineWidth: lw)
                            }
                        }
                    }

                    if model.mode == .absolute60 {
                        ForEach([0, 15, 30, 45], id: \.self) { minute in
                            Text("\(minute)")
                                .font(.system(size: max(12, s * 0.036), weight: .medium, design: .rounded))
                                .foregroundStyle(theme.label)
                                .position(labelPoint(for: minute, center: c, radius: baseR + s * 0.10))
                        }
                    }

                    VStack(spacing: 4) {
                        Text(model.finished ? "00:00" : model.displayClock(at: date))
                            .font(.system(size: r * 0.42, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .foregroundStyle(theme.digits)
                            .frame(maxWidth: r * 1.85)
                        if model.finished {
                            Text(model.strings.timeUp)
                                .font(.system(size: max(11, s * 0.038), weight: .medium, design: .rounded))
                                .foregroundStyle(red)
                        }
                    }
                    .opacity((model.showDigits || model.finished) ? 1 : 0)
                    .animation(.easeInOut(duration: 0.58), value: model.showDigits)
                }
                .frame(width: s, height: s)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .contentShape(Rectangle())
        .onTapGesture { model.toggleDigits() }
    }

    private func ticks(in ctx: GraphicsContext, c: CGPoint, r: CGFloat, s: CGFloat) {
        for i in stride(from: 0, to: 60, by: 5) {
            let major = i % 15 == 0
            let a = Double(i) / 60 * 360 - 90
            let p1 = point(c, radius: r + s * 0.018, angle: a)
            let p2 = point(c, radius: r + s * (major ? 0.06 : 0.045), angle: a)
            var line = Path()
            line.move(to: p1)
            line.addLine(to: p2)
            ctx.stroke(line, with: .color(theme.tick), lineWidth: major ? max(2, s * 0.014) : max(1, s * 0.0075))
        }
    }

    private func labelPoint(for minute: Int, center: CGPoint, radius: CGFloat) -> CGPoint {
        point(center, radius: radius, angle: Double(minute) / 60 * 360 - 90)
    }

    private func point(_ center: CGPoint, radius: CGFloat, angle: Double) -> CGPoint {
        let theta = CGFloat(angle) * .pi / 180
        return CGPoint(x: center.x + radius * cos(theta), y: center.y + radius * sin(theta))
    }

    private func pulseOpacity(for date: Date, active: Bool) -> Double {
        guard active else { return 1 }
        let wave = (sin(date.timeIntervalSinceReferenceDate * 2 * .pi) + 1) / 2
        return 0.4 + wave * 0.6
    }
}
