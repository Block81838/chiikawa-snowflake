import SwiftUI
import AppKit

@MainActor
final class MinecraftTreeLibrary {
    static let shared = MinecraftTreeLibrary()
    let image: CGImage?
    let aspectRatio: CGFloat
    let chiikawaImage: CGImage?
    let chiikawaAspectRatio: CGFloat

    private init() {
        let mc = Self.load(filename: "minecraft_tree.png")
        self.image = mc
        if let cg = mc, cg.height > 0 {
            self.aspectRatio = CGFloat(cg.width) / CGFloat(cg.height)
        } else {
            self.aspectRatio = 296.0 / 512.0
        }

        let ck = Self.load(filename: "chiikawa_tree.png")
        self.chiikawaImage = ck
        if let cg = ck, cg.height > 0 {
            self.chiikawaAspectRatio = CGFloat(cg.width) / CGFloat(cg.height)
        } else {
            self.chiikawaAspectRatio = 341.0 / 512.0
        }
    }

    private static func load(filename: String) -> CGImage? {
        let candidates: [URL] = [
            Bundle.main.resourceURL?.appendingPathComponent("tree/\(filename)"),
            URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Assets/tree/\(filename)")
        ].compactMap { $0 }

        for url in candidates where FileManager.default.fileExists(atPath: url.path) {
            if let nsImg = NSImage(contentsOf: url),
               let cgImg = nsImg.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                return cgImg
            }
        }
        return nil
    }
}

struct SnowOverlayView: View {
    @ObservedObject var settings: AppSettings
    let screen: NSScreen

    @State private var simulation = SnowSimulation()
    @State private var petSimulation = DesktopPetSimulation()
    @State private var lastDate: Date?
    @State private var lastClearTrigger: Int = 0
    @State private var animationTime: TimeInterval = 0

    private var shouldPause: Bool {
        !settings.isSnowing && settings.treeStyle == .off && !settings.showPets
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: shouldPause)) { timeline in
            Canvas { context, size in
                let floorY = size.height
                let dockTopY = screen.frame.maxY - screen.visibleFrame.minY

                // Draw subtle accumulated snow along bottom edge of screen
                if settings.accumulateOnDock {
                    drawAccumulation(context: &context, size: size, floorY: floorY)
                }

                // Draw twinkling Christmas tree standing RIGHT ON TOP of the Dock bar
                if settings.treeStyle != .off {
                    let treeOrigin = CGPoint(x: size.width - 96, y: dockTopY + 2)
                    switch settings.treeStyle {
                    case .minecraft:
                        drawMinecraftChristmasTree(context: &context, baseCenter: treeOrigin, time: animationTime)
                    case .chiikawa:
                        drawChiikawaChristmasTree(context: &context, baseCenter: treeOrigin, time: animationTime)
                    case .off:
                        break
                    }
                }

                // Draw real Chiikawa desktop pets standing right on top of the Dock bar
                if settings.showPets {
                    for pet in petSimulation.pets {
                        ChiikawaPetRenderer.draw(
                            pet: pet,
                            outfit: settings.petOutfit,
                            context: &context,
                            dockTopY: dockTopY
                        )
                    }
                }

                // Draw falling snowflakes
                if settings.isSnowing {
                    drawSnowflakes(context: &context)
                }
            }
            .onChange(of: timeline.date) { _, newDate in
                let dt: TimeInterval
                if let last = lastDate {
                    dt = newDate.timeIntervalSince(last)
                } else {
                    dt = 1.0 / 60.0
                }
                lastDate = newDate
                animationTime += min(max(dt, 0.001), 0.1)

                let screenFrame = screen.frame
                let size = screenFrame.size
                let floorY = size.height

                if settings.clearSnowTrigger != lastClearTrigger {
                    lastClearTrigger = settings.clearSnowTrigger
                    simulation.clearAccumulation()
                }

                simulation.updateBounds(size: size, targetCount: Int(settings.density.rounded()))
                petSimulation.updateBounds(width: size.width, enabledKinds: settings.enabledPets)

                let mouseGlobal = NSEvent.mouseLocation
                let localMouse: CGPoint?
                if screenFrame.contains(mouseGlobal) {
                    localMouse = CGPoint(
                        x: mouseGlobal.x - screenFrame.minX,
                        y: screenFrame.maxY - mouseGlobal.y
                    )
                } else {
                    localMouse = nil
                }

                if settings.showPets {
                    let dockTopY = screenFrame.maxY - screen.visibleFrame.minY
                    petSimulation.step(
                        dt: dt,
                        mouseLocal: localMouse,
                        dockTopY: dockTopY,
                        mousePetInteraction: settings.mousePetInteraction
                    )
                }

                if settings.isSnowing {
                    simulation.step(
                        dt: dt,
                        targetCount: Int(settings.density.rounded()),
                        wind: settings.wind,
                        accumulateOnDock: settings.accumulateOnDock,
                        mouseInteraction: settings.mouseInteraction,
                        mouseLocal: localMouse,
                        floorY: floorY
                    )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onChange(of: settings.clearSnowTrigger) { _, newValue in
            lastClearTrigger = newValue
            simulation.clearAccumulation()
        }
        .onAppear {
            lastClearTrigger = settings.clearSnowTrigger
            simulation.updateBounds(size: screen.frame.size, targetCount: Int(settings.density.rounded()))
            petSimulation.updateBounds(width: screen.frame.width, enabledKinds: settings.enabledPets)
        }
    }

    private func drawSnowflakes(context: inout GraphicsContext) {
        for p in simulation.particles {
            let color = Color.white.opacity(Double(p.opacity))

            if p.isCrystal {
                // Draw delicate 6-point crystal snowflake for foreground flakes
                var crystalContext = context
                crystalContext.translateBy(x: p.x, y: p.y)
                crystalContext.rotate(by: Angle(radians: Double(p.rotation)))

                let r = p.radius * 1.45
                var path = Path()
                for arm in 0..<3 {
                    let angle = CGFloat(arm) * (.pi / 3)
                    let dx = cos(angle) * r
                    let dy = sin(angle) * r
                    path.move(to: CGPoint(x: -dx, y: -dy))
                    path.addLine(to: CGPoint(x: dx, y: dy))

                    // Small side ticks near the tip
                    let tickLen = r * 0.36
                    for sign in [-1.0, 1.0] {
                        let baseX = cos(angle) * r * 0.62 * CGFloat(sign)
                        let baseY = sin(angle) * r * 0.62 * CGFloat(sign)
                        let leftA = angle + 0.55
                        let rightA = angle - 0.55
                        path.move(to: CGPoint(x: baseX, y: baseY))
                        path.addLine(to: CGPoint(
                            x: baseX + cos(leftA) * tickLen * CGFloat(sign),
                            y: baseY + sin(leftA) * tickLen * CGFloat(sign)
                        ))
                        path.move(to: CGPoint(x: baseX, y: baseY))
                        path.addLine(to: CGPoint(
                            x: baseX + cos(rightA) * tickLen * CGFloat(sign),
                            y: baseY + sin(rightA) * tickLen * CGFloat(sign)
                        ))
                    }
                }
                crystalContext.stroke(path, with: .color(color), lineWidth: max(0.9, p.radius * 0.25))
            } else {
                let rect = CGRect(
                    x: p.x - p.radius,
                    y: p.y - p.radius,
                    width: p.radius * 2,
                    height: p.radius * 2
                )
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
    }

    private func drawAccumulation(context: inout GraphicsContext, size: CGSize, floorY: CGFloat) {
        let heights = simulation.accumulation
        guard heights.count >= 2 else { return }

        let hasAnySnow = heights.contains { $0 > 0.25 }
        guard hasAnySnow else { return }

        let bucketW = simulation.bucketWidth
        var driftPath = Path()
        driftPath.move(to: CGPoint(x: 0, y: floorY + 2))

        for i in heights.indices {
            let x = CGFloat(i) * bucketW
            let y = floorY - heights[i]
            if i == 0 {
                driftPath.addLine(to: CGPoint(x: x, y: y))
            } else {
                let prevX = CGFloat(i - 1) * bucketW
                let prevY = floorY - heights[i - 1]
                let midX = (prevX + x) * 0.5
                let midY = (prevY + y) * 0.5
                driftPath.addQuadCurve(to: CGPoint(x: midX, y: midY), control: CGPoint(x: prevX, y: prevY))
            }
        }

        let lastX = size.width
        driftPath.addLine(to: CGPoint(x: lastX, y: floorY - (heights.last ?? 0)))
        driftPath.addLine(to: CGPoint(x: lastX, y: floorY + 2))
        driftPath.closeSubpath()

        context.fill(
            driftPath,
            with: .linearGradient(
                Gradient(colors: [
                    Color.white.opacity(0.68),
                    Color(red: 0.88, green: 0.94, blue: 1.0).opacity(0.28)
                ]),
                startPoint: CGPoint(x: 0, y: floorY - simulation.maxAccumulationHeight),
                endPoint: CGPoint(x: 0, y: floorY)
            )
        )
    }

    private func drawMinecraftChristmasTree(context: inout GraphicsContext, baseCenter: CGPoint, time: TimeInterval) {
        let lib = MinecraftTreeLibrary.shared
        guard let cgImage = lib.image else { return }

        let treeHeight: CGFloat = 196
        let treeWidth = treeHeight * lib.aspectRatio
        let originX = baseCenter.x - treeWidth * 0.5
        let originY = baseCenter.y - treeHeight
        let treeRect = CGRect(x: originX, y: originY, width: treeWidth, height: treeHeight)

        // Subtle contact shadow on top of the Dock bar
        let shadowRect = CGRect(
            x: baseCenter.x - treeWidth * 0.34,
            y: baseCenter.y - 6,
            width: treeWidth * 0.68,
            height: 8
        )
        context.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.22)))

        // Warm pulsing golden aura behind the voxel star
        let starCenter = CGPoint(x: baseCenter.x, y: originY + treeHeight * 0.08)
        let starPulse = 0.65 + 0.35 * sin(time * 3.6)
        let glowRadius: CGFloat = 34 + 7 * CGFloat(sin(time * 3.0))
        let glowRect = CGRect(
            x: starCenter.x - glowRadius,
            y: starCenter.y - glowRadius,
            width: glowRadius * 2,
            height: glowRadius * 2
        )
        context.fill(
            Path(ellipseIn: glowRect),
            with: .radialGradient(
                Gradient(colors: [
                    Color(red: 1.0, green: 0.90, blue: 0.38).opacity(0.42 * starPulse),
                    Color(red: 1.0, green: 0.80, blue: 0.20).opacity(0.0)
                ]),
                center: starCenter,
                startRadius: 2,
                endRadius: glowRadius
            )
        )

        // Draw crisp 3D isometric Minecraft Christmas tree
        context.draw(Image(decorative: cgImage, scale: 1.0), in: treeRect)

        // Subtle twinkling glints on the ornament blocks
        let glints: [(CGFloat, CGFloat, Double, Color)] = [
            (0.41, 0.34, 0.0, Color(red: 1.0, green: 0.92, blue: 0.55)),
            (0.61, 0.44, 1.3, Color(red: 0.55, green: 0.90, blue: 1.0)),
            (0.35, 0.55, 2.4, Color(red: 1.0, green: 0.48, blue: 0.42)),
            (0.64, 0.63, 3.6, Color(red: 1.0, green: 0.94, blue: 0.58)),
            (0.47, 0.69, 4.7, Color(red: 0.55, green: 0.90, blue: 1.0))
        ]
        for (rx, ry, offset, col) in glints {
            let alpha = pow(max(0.0, sin(time * 3.2 + offset)), 3.0) * 0.78
            if alpha > 0.06 {
                let pt = CGPoint(x: originX + treeWidth * rx, y: originY + treeHeight * ry)
                let text = Text("✦")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(col.opacity(alpha))
                context.draw(text, at: pt, anchor: .center)
            }
        }
    }

    private func drawChiikawaChristmasTree(context: inout GraphicsContext, baseCenter: CGPoint, time: TimeInterval) {
        let lib = MinecraftTreeLibrary.shared
        guard let cgImage = lib.chiikawaImage else { return }

        let treeHeight: CGFloat = 196
        let treeWidth = treeHeight * lib.chiikawaAspectRatio
        let originX = baseCenter.x - treeWidth * 0.5
        let originY = baseCenter.y - treeHeight
        let treeRect = CGRect(x: originX, y: originY, width: treeWidth, height: treeHeight)

        // Subtle contact shadow on top of the Dock bar
        let shadowRect = CGRect(
            x: baseCenter.x - treeWidth * 0.36,
            y: baseCenter.y - 6,
            width: treeWidth * 0.72,
            height: 8
        )
        context.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.20)))

        // Warm pulsing golden aura behind the top yellow star
        let starCenter = CGPoint(x: baseCenter.x, y: originY + treeHeight * 0.11)
        let starPulse = 0.65 + 0.35 * sin(time * 3.6)
        let glowRadius: CGFloat = 34 + 7 * CGFloat(sin(time * 3.0))
        let glowRect = CGRect(
            x: starCenter.x - glowRadius,
            y: starCenter.y - glowRadius,
            width: glowRadius * 2,
            height: glowRadius * 2
        )
        context.fill(
            Path(ellipseIn: glowRect),
            with: .radialGradient(
                Gradient(colors: [
                    Color(red: 1.0, green: 0.93, blue: 0.42).opacity(0.45 * starPulse),
                    Color(red: 1.0, green: 0.85, blue: 0.20).opacity(0.0)
                ]),
                center: starCenter,
                startRadius: 2,
                endRadius: glowRadius
            )
        )

        // Draw crisp Chiikawa gingerbread Christmas tree
        context.draw(Image(decorative: cgImage, scale: 1.0), in: treeRect)

        // Gentle twinkling fairy sparkles
        let glints: [(CGFloat, CGFloat, Double, Color)] = [
            (0.45, 0.26, 0.0, Color.white),
            (0.70, 0.56, 1.4, Color(red: 1.0, green: 0.95, blue: 0.58)),
            (0.22, 0.78, 2.7, Color.white),
            (0.79, 0.81, 3.8, Color(red: 1.0, green: 0.92, blue: 0.52)),
            (0.55, 0.88, 5.0, Color.white)
        ]
        for (rx, ry, offset, col) in glints {
            let alpha = pow(max(0.0, sin(time * 3.0 + offset)), 3.0) * 0.82
            if alpha > 0.06 {
                let pt = CGPoint(x: originX + treeWidth * rx, y: originY + treeHeight * ry)
                let text = Text("✦")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(col.opacity(alpha))
                context.draw(text, at: pt, anchor: .center)
            }
        }
    }
}
