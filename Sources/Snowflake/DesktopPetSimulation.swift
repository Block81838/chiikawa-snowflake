import Foundation
import CoreGraphics

enum PetKind: String, CaseIterable, Identifiable {
    case chiikawa
    case hachiware
    case usagi
    case momonga
    case shisa
    case rakko
    case kurimanju
    case furuhonya
    case anoko
    case dekatsuyo
    case siren

    var id: String { rawValue }

    static let defaultSelection: Set<PetKind> = [.chiikawa, .hachiware, .usagi]
}

enum PetBehavior: String, CaseIterable {
    case idle
    case walk
    case work
    case wave
    case jump
    case review
    case look
    case pat
}

struct HeartParticle {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var age: TimeInterval
    var lifetime: TimeInterval
    var size: CGFloat
    var isSparkle: Bool
}

struct DesktopPet {
    let kind: PetKind
    var x: CGFloat
    var targetX: CGFloat
    var facingRight: Bool
    var behavior: PetBehavior
    var stateTimer: TimeInterval
    var stateDuration: TimeInterval
    var animationPhase: Double
    var walkSpeed: CGFloat

    // Mouse interaction state
    var lookDirectionIndex: Int = 0
    var petRubEnergy: Double = 0
    var patCooldown: TimeInterval = 0
    var heartSpawnTimer: TimeInterval = 0
    var hearts: [HeartParticle] = []

    mutating func pickNextBehavior(screenWidth: CGFloat) {
        let minX: CGFloat = 70
        let maxX: CGFloat = max(minX + 60, screenWidth - 190)

        let roll = Double.random(in: 0...1)
        let next: PetBehavior
        if roll < 0.34 {
            next = .walk
        } else if roll < 0.56 {
            next = .idle
        } else if roll < 0.74 {
            next = .work
        } else if roll < 0.85 {
            next = .wave
        } else if roll < 0.94 {
            next = .jump
        } else {
            next = .review
        }

        behavior = next
        stateTimer = 0
        animationPhase = 0

        switch behavior {
        case .walk:
            let distance = CGFloat.random(in: 110...340)
            let direction: CGFloat = Bool.random() ? 1 : -1
            var candidate = x + direction * distance
            if candidate < minX {
                candidate = x + distance
            } else if candidate > maxX {
                candidate = x - distance
            }
            targetX = min(maxX, max(minX, candidate))
            facingRight = targetX >= x
            stateDuration = 12.0
        case .idle:
            stateDuration = Double.random(in: 3.5...6.0)
        case .work:
            stateDuration = Double.random(in: 4.5...7.5)
        case .wave:
            stateDuration = Double.random(in: 2.2...3.8)
        case .jump:
            stateDuration = Double.random(in: 1.8...3.0)
        case .review:
            stateDuration = Double.random(in: 3.0...5.0)
        case .look, .pat:
            stateDuration = 1.6
        }
    }
}

final class DesktopPetSimulation {
    private(set) var pets: [DesktopPet] = []
    private var screenWidth: CGFloat = 0
    private var lastMouseLocal: CGPoint?

    func updateBounds(width: CGFloat, enabledKinds: Set<PetKind>) {
        guard width > 100 else { return }
        screenWidth = width

        syncActiveKinds(enabledKinds)

        let maxX = max(90, width - 190)
        for i in pets.indices {
            pets[i].x = min(maxX, max(70, pets[i].x))
            pets[i].targetX = min(maxX, max(70, pets[i].targetX))
        }
    }

    func syncActiveKinds(_ enabledKinds: Set<PetKind>) {
        let width = max(400, screenWidth)
        let safeW = max(320, width - 220)

        // Remove characters that were turned off
        pets.removeAll { !enabledKinds.contains($0.kind) }

        // Add newly enabled characters without disturbing existing ones
        let existing = Set(pets.map(\.kind))
        for kind in PetKind.allCases where enabledKinds.contains(kind) && !existing.contains(kind) {
            let spawnX: CGFloat
            if pets.isEmpty {
                switch kind {
                case .chiikawa: spawnX = max(90, safeW * 0.30)
                case .hachiware: spawnX = max(180, safeW * 0.50)
                case .usagi: spawnX = max(270, safeW * 0.70)
                default: spawnX = CGFloat.random(in: 90...max(160, safeW))
                }
            } else {
                spawnX = CGFloat.random(in: 90...max(160, safeW))
            }

            let walkSpeed: CGFloat
            switch kind {
            case .usagi: walkSpeed = 76
            case .momonga: walkSpeed = 72
            case .hachiware, .rakko: walkSpeed = 64
            case .dekatsuyo, .anoko: walkSpeed = 48
            default: walkSpeed = 58
            }

            var newPet = DesktopPet(
                kind: kind,
                x: spawnX,
                targetX: spawnX,
                facingRight: Bool.random(),
                behavior: .wave,
                stateTimer: 0,
                stateDuration: Double.random(in: 2.0...4.0),
                animationPhase: Double.random(in: 0...1.5),
                walkSpeed: walkSpeed
            )
            if !pets.isEmpty {
                newPet.pickNextBehavior(screenWidth: width)
            }
            pets.append(newPet)
        }
    }

    func step(
        dt rawDt: TimeInterval,
        mouseLocal: CGPoint?,
        dockTopY: CGFloat,
        mousePetInteraction: Bool
    ) {
        guard screenWidth > 100 else { return }
        let dt = min(max(rawDt, 0.001), 0.05)

        let mouseDelta: CGFloat
        if let current = mouseLocal, let prev = lastMouseLocal {
            mouseDelta = hypot(current.x - prev.x, current.y - prev.y)
        } else {
            mouseDelta = 0
        }
        lastMouseLocal = mouseLocal

        let petCenterOffsetY: CGFloat = 38.0
        let lookRadius: CGFloat = 175.0
        let patRadius: CGFloat = 52.0

        for i in pets.indices {
            pets[i].animationPhase += dt
            pets[i].stateTimer += dt
            pets[i].patCooldown = max(0, pets[i].patCooldown - dt)

            // Update floating hearts/sparkles even after pat ends
            updateHearts(for: &pets[i], dt: dt)

            if mousePetInteraction, let m = mouseLocal {
                let petCenterY = dockTopY - petCenterOffsetY
                let dx = m.x - pets[i].x
                let dy = m.y - petCenterY
                let dist = hypot(dx, dy)

                if dist < patRadius {
                    // Build petting energy faster when rubbing mouse gently over head/body
                    let rubGain = dt * (mouseDelta > 1.5 ? 2.8 : 0.95)
                    pets[i].petRubEnergy = min(1.5, pets[i].petRubEnergy + rubGain)

                    if pets[i].petRubEnergy >= 0.35 && (pets[i].behavior == .pat || pets[i].patCooldown <= 0) {
                        if pets[i].behavior != .pat {
                            pets[i].behavior = .pat
                            pets[i].stateTimer = 0
                            pets[i].animationPhase = 0
                            pets[i].heartSpawnTimer = 0
                        }
                        pets[i].stateDuration = 1.4
                        pets[i].facingRight = dx >= 0
                        pets[i].lookDirectionIndex = directionIndex(dx: dx, dy: dy)

                        // Spawn joyful hearts & sparkles while being patted!
                        pets[i].heartSpawnTimer -= dt
                        if pets[i].heartSpawnTimer <= 0 {
                            spawnHeart(for: &pets[i], dockTopY: dockTopY)
                            pets[i].heartSpawnTimer = mouseDelta > 2.5 ? 0.16 : 0.32
                        }
                        continue
                    }
                } else {
                    pets[i].petRubEnergy = max(0, pets[i].petRubEnergy - dt * 1.6)
                }

                // If currently in pat hold, stay happy until duration expires
                if pets[i].behavior == .pat {
                    if pets[i].stateTimer < pets[i].stateDuration {
                        continue
                    } else {
                        pets[i].patCooldown = 0.6
                        pets[i].pickNextBehavior(screenWidth: screenWidth)
                        continue
                    }
                }

                // Curiosity: look directly at cursor when nearby!
                if dist < lookRadius {
                    pets[i].lookDirectionIndex = directionIndex(dx: dx, dy: dy)
                    if pets[i].behavior != .look {
                        pets[i].behavior = .look
                        pets[i].stateTimer = 0
                        pets[i].animationPhase = 0
                    }
                    pets[i].stateDuration = 0.6
                    continue
                } else if pets[i].behavior == .look {
                    pets[i].pickNextBehavior(screenWidth: screenWidth)
                    continue
                }
            } else {
                pets[i].petRubEnergy = 0
                if pets[i].behavior == .look || pets[i].behavior == .pat {
                    pets[i].pickNextBehavior(screenWidth: screenWidth)
                    continue
                }
            }

            // Standard autonomous desktop pet AI
            switch pets[i].behavior {
            case .walk:
                let dx = pets[i].targetX - pets[i].x
                let stepDist = pets[i].walkSpeed * CGFloat(dt)
                if abs(dx) <= stepDist + 2 || pets[i].stateTimer >= pets[i].stateDuration {
                    pets[i].x = pets[i].targetX
                    pets[i].pickNextBehavior(screenWidth: screenWidth)
                } else {
                    pets[i].facingRight = dx >= 0
                    pets[i].x += (dx >= 0 ? stepDist : -stepDist)
                }
            case .idle, .work, .wave, .jump, .review, .look, .pat:
                if pets[i].stateTimer >= pets[i].stateDuration {
                    pets[i].pickNextBehavior(screenWidth: screenWidth)
                }
            }
        }
    }

    private func directionIndex(dx: CGFloat, dy: CGFloat) -> Int {
        // 16 directions clockwise from 12 o'clock (top = dx:0, dy:-1)
        var angle = atan2(dx, -dy)
        if angle < 0 {
            angle += 2 * .pi
        }
        return Int((angle / (2 * .pi) * 16.0).rounded()) % 16
    }

    private func spawnHeart(for pet: inout DesktopPet, dockTopY: CGFloat) {
        let isSparkle = Double.random(in: 0...1) < 0.3
        let p = HeartParticle(
            x: pet.x + CGFloat.random(in: -22...22),
            y: dockTopY - CGFloat.random(in: 68...84),
            vx: CGFloat.random(in: -18...18),
            vy: -CGFloat.random(in: 28...52),
            age: 0,
            lifetime: Double.random(in: 0.9...1.4),
            size: CGFloat.random(in: 11...16),
            isSparkle: isSparkle
        )
        pet.hearts.append(p)
        if pet.hearts.count > 12 {
            pet.hearts.removeFirst(pet.hearts.count - 12)
        }
    }

    private func updateHearts(for pet: inout DesktopPet, dt: TimeInterval) {
        guard !pet.hearts.isEmpty else { return }
        for i in pet.hearts.indices {
            pet.hearts[i].age += dt
            pet.hearts[i].x += pet.hearts[i].vx * CGFloat(dt) + CGFloat(sin(pet.hearts[i].age * 6.0)) * 0.25
            pet.hearts[i].y += pet.hearts[i].vy * CGFloat(dt)
        }
        pet.hearts.removeAll { $0.age >= $0.lifetime }
    }
}
