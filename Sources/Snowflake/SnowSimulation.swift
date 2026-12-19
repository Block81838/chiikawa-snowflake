import Foundation
import CoreGraphics

struct SnowflakeParticle {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var opacity: CGFloat
    var swayPhase: CGFloat
    var swaySpeed: CGFloat
    var swayAmplitude: CGFloat
    var rotation: CGFloat
    var rotationSpeed: CGFloat
    var isCrystal: Bool
    var depth: CGFloat // 0 = far, 1 = near
}

final class SnowSimulation {
    private(set) var particles: [SnowflakeParticle] = []
    private(set) var accumulation: [CGFloat] = []

    let bucketWidth: CGFloat = 6.0
    let maxAccumulationHeight: CGFloat = 16.0

    private var screenSize: CGSize = .zero
    private var lastMouseLocal: CGPoint?
    private var mouseVelocity: CGVector = .zero
    private var elapsedTime: CGFloat = 0

    func updateBounds(size: CGSize, targetCount: Int) {
        guard size.width > 10, size.height > 10 else { return }
        let sizeChanged = abs(size.width - screenSize.width) > 1 || abs(size.height - screenSize.height) > 1

        if sizeChanged {
            let newBuckets = max(1, Int(ceil(size.width / bucketWidth)))
            if accumulation.isEmpty {
                accumulation = Array(repeating: 0, count: newBuckets)
            } else if newBuckets != accumulation.count {
                var resized = Array(repeating: CGFloat(0), count: newBuckets)
                let scale = CGFloat(accumulation.count - 1) / CGFloat(max(1, newBuckets - 1))
                for i in 0..<newBuckets {
                    let src = min(accumulation.count - 1, max(0, Int((CGFloat(i) * scale).rounded())))
                    resized[i] = accumulation[src]
                }
                accumulation = resized
            }
            screenSize = size
            particles = (0..<max(0, targetCount)).map { _ in
                makeParticle(randomY: true)
            }
        } else {
            syncParticleCount(targetCount)
        }
    }

    func clearAccumulation() {
        for i in accumulation.indices {
            accumulation[i] = 0
        }
    }

    func step(
        dt rawDt: TimeInterval,
        targetCount: Int,
        wind: Double,
        accumulateOnDock: Bool,
        mouseInteraction: Bool,
        mouseLocal: CGPoint?,
        floorY: CGFloat
    ) {
        guard screenSize.width > 10, screenSize.height > 10 else { return }
        let dt = CGFloat(min(max(rawDt, 0.001), 0.05))
        elapsedTime += dt

        syncParticleCount(targetCount)

        // Compute smoothed mouse velocity in local top-down coordinates
        if mouseInteraction, let current = mouseLocal {
            if let prev = lastMouseLocal {
                let rawVx = (current.x - prev.x) / dt
                let rawVy = (current.y - prev.y) / dt
                // Smooth slightly to avoid jitter
                mouseVelocity.dx = mouseVelocity.dx * 0.45 + rawVx * 0.55
                mouseVelocity.dy = mouseVelocity.dy * 0.45 + rawVy * 0.55
            } else {
                mouseVelocity = .zero
            }
            lastMouseLocal = current
        } else {
            lastMouseLocal = nil
            mouseVelocity = .zero
        }

        let mouseSpeed = hypot(mouseVelocity.dx, mouseVelocity.dy)
        let isMouseGusting = mouseInteraction && mouseSpeed > 90 && mouseLocal != nil
        let windBase = CGFloat(wind) * 145.0
        let interactionRadius: CGFloat = 135.0
        let interactionRadiusSq = interactionRadius * interactionRadius

        let width = screenSize.width
        let height = screenSize.height
        let effectiveFloor = min(height, max(120, floorY))
        let bucketCount = accumulation.count

        for i in particles.indices {
            var p = particles[i]

            // Natural horizontal sway + wind scaled by depth
            let depthFactor = 0.45 + p.depth * 0.75
            let sway = sin(elapsedTime * p.swaySpeed + p.swayPhase) * p.swayAmplitude
            let desiredVx = windBase * depthFactor + sway
            let desiredVy = (24 + p.depth * 56)

            // Ease velocity back toward natural drift
            let drag = min(1.0, dt * 2.4)
            p.vx += (desiredVx - p.vx) * drag
            p.vy += (desiredVy - p.vy) * drag

            // Mouse blow physics
            if isMouseGusting, let m = mouseLocal {
                let dx = p.x - m.x
                let dy = p.y - m.y
                let distSq = dx * dx + dy * dy
                if distSq < interactionRadiusSq && distSq > 1 {
                    let dist = sqrt(distSq)
                    let falloff = 1.0 - (dist / interactionRadius)
                    let strength = falloff * falloff
                    let clampedSpeed = min(mouseSpeed, 1800)

                    // Blend directional gust with gentle radial push
                    let nx = dx / dist
                    let ny = dy / dist
                    let gustScale = clampedSpeed * 0.85 * strength * dt * (0.6 + p.depth * 0.6)
                    p.vx += (mouseVelocity.dx / max(1, mouseSpeed)) * gustScale + nx * 240 * strength * dt
                    p.vy += (mouseVelocity.dy / max(1, mouseSpeed)) * gustScale * 0.65 + ny * 180 * strength * dt - 65 * strength * dt
                    p.rotationSpeed += (dx > 0 ? 1 : -1) * strength * dt * 6
                }
            }

            // Clamp maximum velocity so particles don't vanish abruptly
            p.vx = min(max(p.vx, -650), 650)
            p.vy = min(max(p.vy, -420), 340)

            p.x += p.vx * dt
            p.y += p.vy * dt
            p.rotation += p.rotationSpeed * dt
            p.rotationSpeed *= (1.0 - min(1.0, dt * 0.8))

            // Horizontal wrap-around
            if p.x < -20 {
                p.x = width + 18
            } else if p.x > width + 20 {
                p.x = -18
            }

            // Accumulation or recycle at bottom
            if accumulateOnDock && bucketCount > 0 {
                let bucket = min(bucketCount - 1, max(0, Int(p.x / bucketWidth)))
                let surfaceY = effectiveFloor - accumulation[bucket]
                if p.y >= surfaceY && p.vy > 0 {
                    // Add a little snow to this bucket and slight bleed to neighbors
                    let deposit = (0.35 + p.radius * 0.22)
                    if accumulation[bucket] < maxAccumulationHeight {
                        accumulation[bucket] = min(maxAccumulationHeight, accumulation[bucket] + deposit)
                    }
                    if bucket > 0 {
                        accumulation[bucket - 1] = min(maxAccumulationHeight, accumulation[bucket - 1] + deposit * 0.35)
                    }
                    if bucket + 1 < bucketCount {
                        accumulation[bucket + 1] = min(maxAccumulationHeight, accumulation[bucket + 1] + deposit * 0.35)
                    }
                    p = makeParticle(randomY: false)
                } else if p.y > height + 20 {
                    p = makeParticle(randomY: false)
                }
            } else if p.y > effectiveFloor + 12 || p.y > height + 20 {
                p = makeParticle(randomY: false)
            }

            particles[i] = p
        }

        // Smooth snow drift gently so it settles naturally like real snow
        if accumulateOnDock && bucketCount > 2 {
            smoothAccumulation()
        }
    }

    private func smoothAccumulation() {
        let count = accumulation.count
        let maxSlope: CGFloat = 1.65
        for i in 0..<(count - 1) {
            let diff = accumulation[i] - accumulation[i + 1]
            if diff > maxSlope {
                let transfer = (diff - maxSlope) * 0.25
                accumulation[i] -= transfer
                accumulation[i + 1] += transfer
            } else if diff < -maxSlope {
                let transfer = (-diff - maxSlope) * 0.25
                accumulation[i] += transfer
                accumulation[i + 1] -= transfer
            }
        }
    }

    private func syncParticleCount(_ targetCount: Int) {
        let clamped = max(0, min(500, targetCount))
        if particles.count < clamped {
            let needed = clamped - particles.count
            particles.reserveCapacity(clamped)
            for _ in 0..<needed {
                particles.append(makeParticle(randomY: true))
            }
        } else if particles.count > clamped {
            particles.removeLast(particles.count - clamped)
        }
    }

    private func makeParticle(randomY: Bool) -> SnowflakeParticle {
        let depth = CGFloat.random(in: 0...1)
        let radius = 1.15 + depth * 3.1
        let isCrystal = depth > 0.78
        return SnowflakeParticle(
            x: CGFloat.random(in: -10...(screenSize.width + 10)),
            y: randomY ? CGFloat.random(in: -20...max(20, screenSize.height)) : CGFloat.random(in: -35 ... -6),
            vx: 0,
            vy: 24 + depth * 56,
            radius: radius,
            opacity: 0.35 + depth * 0.62,
            swayPhase: CGFloat.random(in: 0...(2 * .pi)),
            swaySpeed: CGFloat.random(in: 0.7...2.1),
            swayAmplitude: CGFloat.random(in: 10...34) * (0.4 + depth * 0.7),
            rotation: CGFloat.random(in: 0...(2 * .pi)),
            rotationSpeed: CGFloat.random(in: -0.9...0.9),
            isCrystal: isCrystal,
            depth: depth
        )
    }
}
