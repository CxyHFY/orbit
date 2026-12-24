import AppKit
import CoreGraphics
import Foundation

// Programmatic macOS squircle icon generator for Orbit (Apple + Antigravity aesthetic)
let outputDir = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath + "/build/Orbit.iconset"

let fm = FileManager.default
try? fm.removeItem(atPath: outputDir)
try fm.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

func drawIcon(pixelSize: Int) -> NSBitmapImageRep {
    let s = CGFloat(pixelSize)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setShouldAntialias(true)
    ctx.setAllowsAntialiasing(true)

    let colorSpace = CGColorSpaceCreateDeviceRGB()

    // macOS app icon safe canvas inset (824 / 1024 proportions)
    let inset = s * 0.095
    let rect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let cornerRadius = rect.width * 0.225
    let squircle = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    // Subtle soft drop shadow beneath squircle
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.018), blur: s * 0.045, color: CGColor(gray: 0, alpha: 0.42))
    ctx.addPath(squircle)
    ctx.setFillColor(CGColor(red: 0.04, green: 0.05, blue: 0.10, alpha: 1))
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle for rich obsidian-glass interior
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    // Deep space obsidian base gradient
    let baseColors = [
        CGColor(red: 0.075, green: 0.09, blue: 0.18, alpha: 1.0),
        CGColor(red: 0.035, green: 0.04, blue: 0.09, alpha: 1.0),
        CGColor(red: 0.018, green: 0.02, blue: 0.045, alpha: 1.0)
    ] as CFArray
    let baseGrad = CGGradient(colorsSpace: colorSpace, colors: baseColors, locations: [0.0, 0.55, 1.0])!
    ctx.drawLinearGradient(
        baseGrad,
        start: CGPoint(x: rect.minX, y: rect.maxY),
        end: CGPoint(x: rect.maxX, y: rect.minY),
        options: []
    )

    // Soft celestial nebula aura behind floating sphere
    let auraCenter = CGPoint(x: rect.midX, y: rect.midY + rect.height * 0.04)
    let auraColors = [
        CGColor(red: 0.36, green: 0.42, blue: 0.98, alpha: 0.48),
        CGColor(red: 0.55, green: 0.34, blue: 0.96, alpha: 0.18),
        CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
    ] as CFArray
    let auraGrad = CGGradient(colorsSpace: colorSpace, colors: auraColors, locations: [0.0, 0.45, 1.0])!
    ctx.drawRadialGradient(
        auraGrad,
        startCenter: auraCenter,
        startRadius: 0,
        endCenter: auraCenter,
        endRadius: rect.width * 0.48,
        options: []
    )

    // Secondary cyan horizon glow
    let cyanCenter = CGPoint(x: rect.midX + rect.width * 0.22, y: rect.midY + rect.height * 0.18)
    let cyanColors = [
        CGColor(red: 0.22, green: 0.78, blue: 0.99, alpha: 0.28),
        CGColor(red: 0.22, green: 0.78, blue: 0.99, alpha: 0.0)
    ] as CFArray
    let cyanGrad = CGGradient(colorsSpace: colorSpace, colors: cyanColors, locations: [0.0, 1.0])!
    ctx.drawRadialGradient(cyanGrad, startCenter: cyanCenter, startRadius: 0, endCenter: cyanCenter, endRadius: rect.width * 0.34, options: [])

    // Subtle specular glass highlight along upper edge
    let sheenCenter = CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.05)
    let sheenColors = [
        CGColor(red: 1, green: 1, blue: 1, alpha: 0.16),
        CGColor(red: 1, green: 1, blue: 1, alpha: 0.0)
    ] as CFArray
    let sheenGrad = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0])!
    ctx.drawRadialGradient(sheenGrad, startCenter: sheenCenter, startRadius: 0, endCenter: sheenCenter, endRadius: rect.width * 0.52, options: [])

    let center = CGPoint(x: rect.midX, y: rect.midY)

    // Back half of tilted orbital ring
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    ctx.rotate(by: -0.42)
    let rx = rect.width * 0.33
    let ry = rect.height * 0.135
    let ringRect = CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2)
    ctx.setStrokeColor(CGColor(red: 0.56, green: 0.62, blue: 1.0, alpha: 0.36))
    ctx.setLineWidth(max(1.5, s * 0.032))
    ctx.strokeEllipse(in: ringRect)
    ctx.restoreGState()

    // Central weightless pearl / prism sphere
    let orbRadius = rect.width * 0.155
    let orbCenter = CGPoint(x: center.x, y: center.y + rect.height * 0.015)
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: orbCenter.x - orbRadius, y: orbCenter.y - orbRadius, width: orbRadius * 2, height: orbRadius * 2))
    ctx.clip()

    let orbColors = [
        CGColor(red: 0.99, green: 0.99, blue: 1.0, alpha: 1.0),
        CGColor(red: 0.72, green: 0.78, blue: 1.0, alpha: 1.0),
        CGColor(red: 0.38, green: 0.36, blue: 0.92, alpha: 1.0),
        CGColor(red: 0.16, green: 0.22, blue: 0.56, alpha: 1.0)
    ] as CFArray
    let orbGrad = CGGradient(colorsSpace: colorSpace, colors: orbColors, locations: [0.0, 0.36, 0.76, 1.0])!
    ctx.drawRadialGradient(
        orbGrad,
        startCenter: CGPoint(x: orbCenter.x - orbRadius * 0.32, y: orbCenter.y + orbRadius * 0.36),
        startRadius: 0,
        endCenter: orbCenter,
        endRadius: orbRadius * 1.15,
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    ctx.restoreGState()

    // Front arc of tilted orbital ring — clip lower half of exact same ellipse for seamless width
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    ctx.rotate(by: -0.42)
    ctx.clip(to: CGRect(x: -rx * 1.3, y: -ry * 1.6, width: rx * 2.6, height: ry * 1.6))
    ctx.addEllipse(in: ringRect)
    ctx.setLineWidth(max(1.5, s * 0.032))
    ctx.replacePathWithStrokedPath()
    ctx.clip()

    let ringGradColors = [
        CGColor(red: 0.56, green: 0.62, blue: 1.0, alpha: 0.0),
        CGColor(red: 0.48, green: 0.56, blue: 1.0, alpha: 0.96),
        CGColor(red: 0.94, green: 0.97, blue: 1.0, alpha: 1.0),
        CGColor(red: 0.28, green: 0.82, blue: 1.0, alpha: 0.96),
        CGColor(red: 0.56, green: 0.62, blue: 1.0, alpha: 0.0)
    ] as CFArray
    let ringGrad = CGGradient(colorsSpace: colorSpace, colors: ringGradColors, locations: [0.0, 0.20, 0.5, 0.80, 1.0])!
    ctx.drawLinearGradient(ringGrad, start: CGPoint(x: -rx, y: 0), end: CGPoint(x: rx, y: 0), options: [])
    ctx.restoreGState()

    // Tiny glowing satellite node floating on upper-right orbit
    let satRadius = rect.width * 0.038
    let satCenter = CGPoint(x: center.x + rect.width * 0.26, y: center.y + rect.height * 0.145)
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.025, color: CGColor(red: 0.30, green: 0.84, blue: 1.0, alpha: 0.95))
    ctx.setFillColor(CGColor(red: 0.86, green: 0.97, blue: 1.0, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: satCenter.x - satRadius, y: satCenter.y - satRadius, width: satRadius * 2, height: satRadius * 2))
    ctx.restoreGState()

    // Crisp rim specular border inside squircle
    ctx.addPath(squircle)
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.20))
    ctx.setLineWidth(max(1.0, s * 0.008))
    ctx.strokePath()

    ctx.restoreGState() // end squircle clip
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let sizes: [(name: String, px: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for item in sizes {
    let rep = drawIcon(pixelSize: item.px)
    let data = rep.representation(using: .png, properties: [:])!
    let url = URL(fileURLWithPath: outputDir).appendingPathComponent(item.name)
    try data.write(to: url)
}
print("Generated \(sizes.count) icon PNGs in \(outputDir)")
