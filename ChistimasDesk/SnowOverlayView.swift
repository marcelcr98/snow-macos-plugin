
import SwiftUI

// MARK: - Snowflake Model

private struct Snowflake {
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let speed: CGFloat
    let drift: CGFloat
    let phase: CGFloat
    let opacity: Double
}

// MARK: - Snow Overlay View

struct SnowOverlayView: View {

    @ObservedObject var model: ChristmasDeskModel
    @ObservedObject var tracker: WindowSnowTracker

    // Generate snow particles only once
    private let flakes: [Snowflake] = (0..<260).map { _ in
        Snowflake(
            x: .random(in: 0...1),
            y: .random(in: 0...1),
            radius: .random(in: 1...3.5),
            speed: .random(in: 18...75),
            drift: .random(in: 5...24),
            phase: .random(in: 0...(2 * .pi)),
            opacity: .random(in: 0.45...0.95)
        )
    }

    var body: some View {

        TimelineView(.animation) { timeline in

            Canvas { context, size in

                guard size.width > 0,
                      size.height > 0 else {
                    return
                }

                let time = timeline.date.timeIntervalSinceReferenceDate

                // MARK: Falling Snow

                if model.snowEnabled {

                    let count = min(
                        flakes.count,
                        max(1, Int(model.snowAmount))
                    )

                    for flake in flakes.prefix(count) {

                        let fall = CGFloat(time)
                            * flake.speed
                            * CGFloat(model.snowSpeed)

                        let y = (
                            flake.y * size.height + fall
                        ).truncatingRemainder(
                            dividingBy: size.height
                        )

                        let sway = sin(
                            CGFloat(time) * 0.7 + flake.phase
                        ) * flake.drift

                        let x = flake.x * size.width + sway

                        let dot = CGRect(
                            x: x,
                            y: y,
                            width: flake.radius * 2,
                            height: flake.radius * 2
                        )

                        context.fill(
                            Path(ellipseIn: dot),
                            with: .color(
                                .white.opacity(flake.opacity)
                            )
                        )
                    }
                }

                // MARK: Snow on Window Tops

                if model.windowSnowEnabled {

                    for segment in tracker.snowSegments {

                        drawSnowCap(
                            in: segment.offsetBy(
                                dx: 0,
                                dy: -13
                            ),
                            context: &context
                        )
                    }
                }
            }
        }
        .background(Color.clear)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Realistic Accumulated Snow

    private func drawSnowCap(
        in rect: CGRect,
        context: inout GraphicsContext
    ) {

        let x = rect.minX
        let y = rect.minY
        let width = rect.width

        guard width > 15 else {
            return
        }

        // Snow thickness
        let depth: CGFloat = 19

        // Irregular snow formations
        let segments = max(
            3,
            Int(width / 65)
        )

        var snowPath = Path()

        snowPath.move(
            to: CGPoint(
                x: x,
                y: y + 11
            )
        )

        // MARK: Natural Snow Shape

        for i in 0..<segments {

            let start = CGFloat(i) / CGFloat(segments)
            let end = CGFloat(i + 1) / CGFloat(segments)

            let startX = x + width * start
            let endX = x + width * end

            let variation1 = CGFloat(
                sin(Double(i) * 2.4 + 1.2)
            ) * 4

            let variation2 = CGFloat(
                cos(Double(i) * 1.8 + 0.5)
            ) * 3

            let peak = y + 4 + variation1
            let endY = y + 7 + variation2

            snowPath.addCurve(
                to: CGPoint(
                    x: endX,
                    y: endY
                ),
                control1: CGPoint(
                    x: startX + (endX - startX) * 0.30,
                    y: peak - 9
                ),
                control2: CGPoint(
                    x: startX + (endX - startX) * 0.72,
                    y: peak - 7
                )
            )
        }

        // MARK: Snow Bottom Edge

        snowPath.addLine(
            to: CGPoint(
                x: x + width,
                y: y + depth
            )
        )

        snowPath.addCurve(
            to: CGPoint(
                x: x,
                y: y + depth
            ),
            control1: CGPoint(
                x: x + width * 0.65,
                y: y + depth + 2
            ),
            control2: CGPoint(
                x: x + width * 0.30,
                y: y + depth - 1
            )
        )

        snowPath.closeSubpath()

        // MARK: Blue Shadow

        context.fill(
            snowPath.offsetBy(
                dx: 0,
                dy: 3
            ),
            with: .color(
                Color(
                    red: 0.38,
                    green: 0.55,
                    blue: 0.72
                ).opacity(0.28)
            )
        )

        // MARK: Main Snow Gradient

        context.fill(
            snowPath,
            with: .linearGradient(
                Gradient(
                    colors: [
                        Color.white,
                        Color(
                            red: 0.94,
                            green: 0.97,
                            blue: 1.0
                        ),
                        Color(
                            red: 0.79,
                            green: 0.87,
                            blue: 0.96
                        )
                    ]
                ),
                startPoint: CGPoint(
                    x: x,
                    y: y
                ),
                endPoint: CGPoint(
                    x: x,
                    y: y + depth
                )
            )
        )

        // MARK: White Highlights

        var highlight = Path()

        highlight.move(
            to: CGPoint(
                x: x + 8,
                y: y + 8
            )
        )

        highlight.addQuadCurve(
            to: CGPoint(
                x: x + width * 0.45,
                y: y + 5
            ),
            control: CGPoint(
                x: x + width * 0.20,
                y: y - 1
            )
        )

        context.stroke(
            highlight,
            with: .color(
                .white.opacity(0.85)
            ),
            lineWidth: 1.8
        )
    }
}




//in: rect.offsetBy(dx: 0, dy: -7),

