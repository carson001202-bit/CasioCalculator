import AppKit
import CoreGraphics

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.icns"

func renderIcon(pixelSize: Int) -> Data {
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
    rep.size = NSSize(width: pixelSize, height: pixelSize)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext
    let s = CGFloat(pixelSize)

    let inset = s * 0.095
    let cardRect = CGRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let corner = cardRect.width * 0.225

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.02), blur: s * 0.035, color: NSColor.black.withAlphaComponent(0.35).cgColor)
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: corner, cornerHeight: corner, transform: nil)
    ctx.addPath(cardPath)
    ctx.setFillColor(NSColor(calibratedRed: 0.14, green: 0.14, blue: 0.16, alpha: 1.0).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()

    let colors = [
        NSColor(calibratedRed: 0.20, green: 0.20, blue: 0.22, alpha: 1.0).cgColor,
        NSColor(calibratedRed: 0.10, green: 0.10, blue: 0.12, alpha: 1.0).cgColor
    ] as CFArray
    let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: s / 2, y: cardRect.maxY), end: CGPoint(x: s / 2, y: cardRect.minY), options: [])

    let dispPadX = cardRect.width * 0.11
    let dispH = cardRect.height * 0.20
    let dispRect = CGRect(x: cardRect.minX + dispPadX, y: cardRect.maxY - cardRect.height * 0.11 - dispH, width: cardRect.width - 2 * dispPadX, height: dispH)
    let dispPath = CGPath(roundedRect: dispRect, cornerWidth: dispH * 0.28, cornerHeight: dispH * 0.28, transform: nil)
    ctx.addPath(dispPath)
    ctx.setFillColor(NSColor(calibratedRed: 0.07, green: 0.08, blue: 0.09, alpha: 0.95).cgColor)
    ctx.fillPath()

    let dotR = dispH * 0.16
    ctx.setFillColor(NSColor(calibratedRed: 1.0, green: 0.62, blue: 0.04, alpha: 0.95).cgColor)
    ctx.fillEllipse(in: CGRect(x: dispRect.maxX - dispH * 0.55, y: dispRect.midY - dotR, width: dotR * 2, height: dotR * 2))

    let gridLeft = cardRect.minX + dispPadX
    let gridBottom = cardRect.minY + cardRect.height * 0.11
    let gridW = cardRect.width - 2 * dispPadX
    let gridH = dispRect.minY - gridBottom - cardRect.height * 0.08
    let gap = gridW * 0.085
    let btnW = (gridW - 2 * gap) / 3.0
    let btnH = (gridH - 2 * gap) / 3.0

    for row in 0..<3 {
        for col in 0..<3 {
            let bx = gridLeft + CGFloat(col) * (btnW + gap)
            let by = gridBottom + CGFloat(row) * (btnH + gap)
            let rect = CGRect(x: bx, y: by, width: btnW, height: btnH)
            let path = CGPath(roundedRect: rect, cornerWidth: btnH * 0.42, cornerHeight: btnH * 0.42, transform: nil)
            ctx.addPath(path)

            if col == 2 {
                ctx.setFillColor(NSColor(calibratedRed: 1.0, green: 0.62, blue: 0.04, alpha: 1.0).cgColor)
            } else if row == 2 {
                ctx.setFillColor(NSColor(white: 0.36, alpha: 1.0).cgColor)
            } else {
                ctx.setFillColor(NSColor(white: 0.27, alpha: 1.0).cgColor)
            }
            ctx.fillPath()
        }
    }

    ctx.restoreGState()
    ctx.addPath(cardPath)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.16).cgColor)
    ctx.setLineWidth(max(1.0, s * 0.008))
    ctx.strokePath()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

func appendUInt32BE(_ data: inout Data, _ val: UInt32) {
    var be = val.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

// Standard macOS ICNS PNG entries
let entries: [(String, Int)] = [
    ("icp4", 16),
    ("icp5", 32),
    ("ic11", 32),
    ("icp6", 64),
    ("ic12", 64),
    ("ic07", 128),
    ("ic08", 256),
    ("ic13", 256),
    ("ic09", 512),
    ("ic14", 512),
    ("ic10", 1024)
]

var body = Data()
for (code, px) in entries {
    let png = renderIcon(pixelSize: px)
    body.append(contentsOf: code.utf8)
    appendUInt32BE(&body, UInt32(8 + png.count))
    body.append(png)
}

var icns = Data("icns".utf8)
appendUInt32BE(&icns, UInt32(8 + body.count))
icns.append(body)

try icns.write(to: URL(fileURLWithPath: outPath))
print("Generated \(outPath) (\(icns.count) bytes)")
