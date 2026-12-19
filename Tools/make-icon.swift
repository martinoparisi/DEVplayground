// Renders the Dev Playground app icon at every macOS size.
// Usage: swift Tools/make-icon.swift Resources/Assets.xcassets/AppIcon.appiconset
import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")

func render(size: Int) -> Data {
    let s = CGFloat(size)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext

    // Apple icon grid: 824/1024 body, centred, continuous corners.
    let inset = s * 100 / 1024
    let body = CGRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let radius = body.width * 0.225
    let path = CGPath(roundedRect: body, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // Drop shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.03, color: NSColor.black.withAlphaComponent(0.35).cgColor)
    ctx.addPath(path)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // Graphite body gradient
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    let colors = [NSColor(srgbRed: 0.20, green: 0.22, blue: 0.26, alpha: 1).cgColor,
                  NSColor(srgbRed: 0.08, green: 0.09, blue: 0.11, alpha: 1).cgColor] as CFArray
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: body.maxY), end: CGPoint(x: 0, y: body.minY), options: [])

    // Subtle grid texture: a playground "canvas"
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.035).cgColor)
    ctx.setLineWidth(max(1, s / 512))
    let step = body.width / 8
    for i in 1..<8 {
        let x = body.minX + CGFloat(i) * step
        ctx.move(to: CGPoint(x: x, y: body.minY)); ctx.addLine(to: CGPoint(x: x, y: body.maxY))
        let y = body.minY + CGFloat(i) * step
        ctx.move(to: CGPoint(x: body.minX, y: y)); ctx.addLine(to: CGPoint(x: body.maxX, y: y))
    }
    ctx.strokePath()

    // Top highlight
    let highlight = [NSColor.white.withAlphaComponent(0.10).cgColor, NSColor.white.withAlphaComponent(0).cgColor] as CFArray
    let hg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: highlight, locations: [0, 1])!
    ctx.drawLinearGradient(hg, start: CGPoint(x: 0, y: body.maxY), end: CGPoint(x: 0, y: body.midY), options: [])
    ctx.restoreGState()

    // Inner border
    ctx.addPath(CGPath(roundedRect: body.insetBy(dx: s * 0.004, dy: s * 0.004), cornerWidth: radius, cornerHeight: radius, transform: nil))
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.12).cgColor)
    ctx.setLineWidth(max(1, s * 0.006))
    ctx.strokePath()

    // Prompt glyph: chevron + cursor bar in teal
    let teal = NSColor(srgbRed: 0.24, green: 0.81, blue: 0.71, alpha: 1).cgColor
    ctx.setStrokeColor(teal)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.setLineWidth(body.width * 0.085)
    let cx = body.minX + body.width * 0.30, cy = body.midY + body.height * 0.02
    let h = body.height * 0.17
    ctx.move(to: CGPoint(x: cx, y: cy + h))
    ctx.addLine(to: CGPoint(x: cx + h * 1.05, y: cy))
    ctx.addLine(to: CGPoint(x: cx, y: cy - h))
    ctx.strokePath()

    ctx.setFillColor(teal)
    let bar = CGRect(x: body.minX + body.width * 0.52, y: cy - h - body.height * 0.0425, width: body.width * 0.24, height: body.height * 0.085)
    ctx.addPath(CGPath(roundedRect: bar, cornerWidth: bar.height / 2, cornerHeight: bar.height / 2, transform: nil))
    ctx.fillPath()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for size in [16, 32, 64, 128, 256, 512, 1024] {
    try! render(size: size).write(to: output.appendingPathComponent("icon_\(size).png"))
}
print("wrote icons to \(output.path)")
