import AppKit
import SwiftUI

struct HeadAnchor {
    /// Horizontal center of upper body inside cell, normalized 0...1.
    let centerXRatio: CGFloat
    /// Topmost opaque pixel of head/ears inside cell, normalized 0...1 (top-down).
    let topYRatio: CGFloat
}

struct PetSpriteSheet {
    static let columns = 8
    static let rows = 11
    static let cellWidth = 192
    static let cellHeight = 208

    let frames: [[CGImage]]
    let anchors: [[HeadAnchor]]
    /// Fraction of cell height from the bottom edge that is completely transparent (measured from idle frame 0).
    let bottomPaddingRatio: CGFloat

    init?(url: URL) {
        guard let nsImage = NSImage(contentsOf: url),
              let cgImage = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }

        let rowCounts = [6, 8, 8, 4, 5, 8, 6, 6, 6, 8, 8]
        var sliced: [[CGImage]] = []
        var computedAnchors: [[HeadAnchor]] = []
        sliced.reserveCapacity(rowCounts.count)
        computedAnchors.reserveCapacity(rowCounts.count)

        let actualCellW = cgImage.width / Self.columns
        let actualCellH = cgImage.height / Self.rows

        for (r, count) in rowCounts.enumerated() {
            var rowFrames: [CGImage] = []
            var rowAnchors: [HeadAnchor] = []
            rowFrames.reserveCapacity(count)
            rowAnchors.reserveCapacity(count)
            for c in 0..<count {
                let rect = CGRect(
                    x: c * actualCellW,
                    y: r * actualCellH,
                    width: actualCellW,
                    height: actualCellH
                )
                if let cropped = cgImage.cropping(to: rect) {
                    rowFrames.append(cropped)
                    rowAnchors.append(Self.measureHeadAnchor(image: cropped))
                }
            }
            sliced.append(rowFrames)
            computedAnchors.append(rowAnchors)
        }

        self.frames = sliced
        self.anchors = computedAnchors
        if let first = sliced.first?.first {
            self.bottomPaddingRatio = Self.measureBottomPaddingRatio(image: first)
        } else {
            self.bottomPaddingRatio = 0.08
        }
    }

    private static func measureHeadAnchor(image: CGImage) -> HeadAnchor {
        let w = image.width
        let h = image.height
        guard w > 0, h > 0 else {
            return HeadAnchor(centerXRatio: 0.5, topYRatio: 0.12)
        }

        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &pixels,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return HeadAnchor(centerXRatio: 0.5, topYRatio: 0.12)
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

        var topY: Int? = nil
        var sumX = 0
        var countX = 0

        for y in 0..<h {
            let rowStart = y * w * 4
            for x in 0..<w {
                if pixels[rowStart + x * 4 + 3] > 80 {
                    if topY == nil {
                        topY = y
                    }
                    if let t = topY, y >= t && y <= t + Int(Double(h) * 0.42) {
                        sumX += x
                        countX += 1
                    }
                }
            }
        }

        guard let foundTopY = topY, countX > 0 else {
            return HeadAnchor(centerXRatio: 0.5, topYRatio: 0.12)
        }

        return HeadAnchor(
            centerXRatio: (CGFloat(sumX) / CGFloat(countX)) / CGFloat(w),
            topYRatio: CGFloat(foundTopY) / CGFloat(h)
        )
    }

    private static func measureBottomPaddingRatio(image: CGImage) -> CGFloat {
        let w = image.width
        let h = image.height
        guard w > 0, h > 0 else { return 0.08 }

        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &pixels,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return 0.08
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

        var emptyRows = 0
        for y in stride(from: h - 1, through: 0, by: -1) {
            var foundOpaque = false
            let rowStart = y * w * 4
            for x in 0..<w {
                if pixels[rowStart + x * 4 + 3] > 24 {
                    foundOpaque = true
                    break
                }
            }
            if foundOpaque {
                break
            }
            emptyRows += 1
        }
        return CGFloat(emptyRows) / CGFloat(h)
    }

    func frameAndAnchor(row: Int, index: Int) -> (CGImage, HeadAnchor)? {
        guard row >= 0, row < frames.count, !frames[row].isEmpty else { return nil }
        let idx = index % frames[row].count
        return (frames[row][idx], anchors[row][idx])
    }
}

@MainActor
final class SpriteSheetLibrary {
    static let shared = SpriteSheetLibrary()
    private var sheets: [PetKind: PetSpriteSheet] = [:]
    let santaHatImage: CGImage?
    let santaHatAspect: CGFloat

    private init() {
        if let hatURL = Self.locateAsset(pathComponents: ["pets", "santa_hat.png"]),
           let hatNS = NSImage(contentsOf: hatURL),
           let hatCG = hatNS.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            self.santaHatImage = hatCG
            self.santaHatAspect = CGFloat(hatCG.height) / CGFloat(max(1, hatCG.width))
        } else {
            self.santaHatImage = nil
            self.santaHatAspect = 0.7
        }
    }

    func sheet(for kind: PetKind) -> PetSpriteSheet? {
        if let cached = sheets[kind] {
            return cached
        }
        if let url = Self.locateAsset(pathComponents: ["pets", kind.rawValue, "spritesheet.png"]),
           let loaded = PetSpriteSheet(url: url) {
            sheets[kind] = loaded
            return loaded
        }
        return nil
    }

    private static func locateAsset(pathComponents: [String]) -> URL? {
        if let resourceURL = Bundle.main.resourceURL {
            var bundled = resourceURL
            for part in pathComponents {
                bundled = bundled.appendingPathComponent(part)
            }
            if FileManager.default.fileExists(atPath: bundled.path) {
                return bundled
            }
        }

        var cwdURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Assets")
        for part in pathComponents {
            cwdURL = cwdURL.appendingPathComponent(part)
        }
        if FileManager.default.fileExists(atPath: cwdURL.path) {
            return cwdURL
        }

        return nil
    }
}

@MainActor
enum ChiikawaPetRenderer {
    static let drawHeight: CGFloat = 86
    static let drawWidth: CGFloat = drawHeight * (CGFloat(PetSpriteSheet.cellWidth) / CGFloat(PetSpriteSheet.cellHeight))

    private struct HatMetrics {
        let widthScale: CGFloat
        let sinkFraction: CGFloat
        let xOffsetRatio: CGFloat
    }

    private static func hatMetrics(for kind: PetKind) -> HatMetrics {
        switch kind {
        case .chiikawa:
            return HatMetrics(widthScale: 0.50, sinkFraction: 0.145, xOffsetRatio: 0.02)
        case .hachiware:
            return HatMetrics(widthScale: 0.48, sinkFraction: 0.145, xOffsetRatio: 0.02)
        case .usagi:
            return HatMetrics(widthScale: 0.36, sinkFraction: 0.255, xOffsetRatio: 0.015)
        case .momonga:
            return HatMetrics(widthScale: 0.46, sinkFraction: 0.17, xOffsetRatio: 0.015)
        case .shisa:
            return HatMetrics(widthScale: 0.46, sinkFraction: 0.15, xOffsetRatio: 0.015)
        case .rakko:
            return HatMetrics(widthScale: 0.46, sinkFraction: 0.15, xOffsetRatio: 0.015)
        case .kurimanju:
            return HatMetrics(widthScale: 0.46, sinkFraction: 0.14, xOffsetRatio: 0.015)
        case .furuhonya:
            return HatMetrics(widthScale: 0.44, sinkFraction: 0.17, xOffsetRatio: 0.015)
        case .anoko:
            return HatMetrics(widthScale: 0.44, sinkFraction: 0.16, xOffsetRatio: 0.015)
        case .dekatsuyo:
            return HatMetrics(widthScale: 0.48, sinkFraction: 0.15, xOffsetRatio: 0.015)
        case .siren:
            return HatMetrics(widthScale: 0.44, sinkFraction: 0.16, xOffsetRatio: 0.015)
        }
    }

    static func draw(pet: DesktopPet, outfit: PetOutfit, context: inout GraphicsContext, dockTopY: CGFloat) {
        let library = SpriteSheetLibrary.shared
        guard let sheet = library.sheet(for: pet.kind) else { return }

        let row: Int
        let frameIndex: Int
        switch pet.behavior {
        case .idle:
            row = 0
            frameIndex = Int(pet.animationPhase * 5.5)
        case .walk:
            row = pet.facingRight ? 1 : 2
            frameIndex = Int(pet.animationPhase * 10.0)
        case .wave:
            row = 3
            frameIndex = Int(pet.animationPhase * 5.5)
        case .jump:
            row = 4
            frameIndex = Int(pet.animationPhase * 6.5)
        case .work:
            row = 7
            frameIndex = Int(pet.animationPhase * 7.0)
        case .review:
            row = 8
            frameIndex = Int(pet.animationPhase * 5.0)
        case .look:
            // Rows 9 & 10 hold 16 clockwise look directions from 12 o'clock
            row = 9 + (pet.lookDirectionIndex / 8)
            frameIndex = pet.lookDirectionIndex % 8
        case .pat:
            // Happy bouncy jump / wave celebration when getting head-pats!
            row = (pet.kind == .hachiware) ? 3 : 4
            frameIndex = Int(pet.animationPhase * 7.5)
        }

        guard let (cgFrame, anchor) = sheet.frameAndAnchor(row: row, index: frameIndex) else { return }

        // Place feet RIGHT on top of the Dock line (dockTopY)
        let paddingOffset = drawHeight * sheet.bottomPaddingRatio
        let drawOriginY = dockTopY - drawHeight + paddingOffset + 2
        let drawOriginX = pet.x - drawWidth * 0.5
        let rect = CGRect(x: drawOriginX, y: drawOriginY, width: drawWidth, height: drawHeight)

        // 1. Draw the clean, unclipped original character frame
        context.draw(Image(decorative: cgFrame, scale: 1.0), in: rect)

        // 2. If Santa Hat outfit is active, draw the hat dynamically above the character's head
        //    (never clipped by sprite-sheet cell borders, with lively jump/walk/pat bounce!)
        if outfit == .santa, let hatCG = library.santaHatImage {
            let m = hatMetrics(for: pet.kind)
            let hatW = drawWidth * m.widthScale
            let hatH = hatW * library.santaHatAspect

            // Subtle playful bounce & tilt when jumping, running, waving, working, or being patted
            let phase = pet.animationPhase
            let bounceY: CGFloat
            let tilt: Double
            switch pet.behavior {
            case .pat:
                bounceY = -abs(CGFloat(sin(phase * 14.0))) * 4.5
                tilt = sin(phase * 12.0) * 0.14
            case .jump:
                bounceY = -abs(CGFloat(sin(phase * 13.0))) * 4.2
                tilt = sin(phase * 10.0) * 0.12
            case .walk:
                bounceY = -abs(CGFloat(sin(phase * 10.0))) * 2.0
                tilt = sin(phase * 10.0) * 0.08
            case .work:
                bounceY = -abs(CGFloat(sin(phase * 8.0))) * 1.4
                tilt = sin(phase * 8.0) * 0.06
            case .wave:
                bounceY = CGFloat(sin(phase * 6.0)) * 0.8
                tilt = sin(phase * 6.0) * 0.07
            case .look:
                bounceY = 0
                tilt = Double(sin(Double(pet.lookDirectionIndex) / 16.0 * 2.0 * .pi)) * 0.08
            case .idle, .review:
                bounceY = CGFloat(sin(phase * 2.6)) * 0.6
                tilt = sin(phase * 2.0) * 0.03
            }

            let brimBottomY = drawOriginY + drawHeight * (anchor.topYRatio + m.sinkFraction) + bounceY
            let centerX = drawOriginX + drawWidth * (anchor.centerXRatio + m.xOffsetRatio)
            let hatCenterY = brimBottomY - hatH * 0.5

            var hatCtx = context
            hatCtx.translateBy(x: centerX, y: hatCenterY)
            hatCtx.rotate(by: Angle(radians: tilt))
            if row == 2 || (pet.behavior == .look && pet.lookDirectionIndex >= 9 && pet.lookDirectionIndex <= 15) {
                // Flip hat when running or looking left so the floppy pom-pom trails naturally
                hatCtx.scaleBy(x: -1, y: 1)
            }
            let hatRect = CGRect(x: -hatW * 0.5, y: -hatH * 0.5, width: hatW, height: hatH)
            hatCtx.draw(Image(decorative: hatCG, scale: 1.0), in: hatRect)
        }

        // 3. Draw joyful floating hearts & sparkles from head-patting
        for heart in pet.hearts {
            let progress = heart.age / heart.lifetime
            let alpha = max(0.0, 1.0 - progress * progress)
            let scale = 0.85 + 0.35 * CGFloat(sin(progress * .pi))
            let symbol = heart.isSparkle ? "✦" : "♥"
            let color = heart.isSparkle
                ? Color(red: 1.0, green: 0.82, blue: 0.25).opacity(alpha)
                : Color(red: 1.0, green: 0.42, blue: 0.58).opacity(alpha)
            let text = Text(symbol)
                .font(.system(size: heart.size * scale, weight: .bold))
                .foregroundColor(color)
            context.draw(text, at: CGPoint(x: heart.x, y: heart.y), anchor: .center)
        }
    }
}
