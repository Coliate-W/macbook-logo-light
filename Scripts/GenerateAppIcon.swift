import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count == 2 else {
    fatalError("Usage: GenerateAppIcon.swift <iconset-directory>")
}

let iconsetURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let iconFiles: [(String, Int)] = [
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

for (name, size) in iconFiles {
    let image = renderIcon(size: size)
    let destination = iconsetURL.appendingPathComponent(name)
    try image.write(to: destination, options: .atomic)
}

func renderIcon(size: Int) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    let graphics = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = graphics
    graphics.imageInterpolation = .high

    let context = graphics.cgContext
    let dimension = CGFloat(size)
    let canvas = CGRect(x: 0, y: 0, width: dimension, height: dimension)
    let backgroundPath = CGPath(
        roundedRect: canvas,
        cornerWidth: dimension * 0.22,
        cornerHeight: dimension * 0.22,
        transform: nil
    )

    context.addPath(backgroundPath)
    context.clip()

    let background = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [
            NSColor(calibratedRed: 0.055, green: 0.09, blue: 0.19, alpha: 1).cgColor,
            NSColor(calibratedRed: 0.13, green: 0.19, blue: 0.31, alpha: 1).cgColor
        ] as CFArray,
        locations: [0, 1]
    )!
    context.drawLinearGradient(
        background,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: dimension, y: dimension),
        options: []
    )

    let glow = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [
            NSColor(calibratedRed: 1, green: 0.66, blue: 0.25, alpha: 0.55).cgColor,
            NSColor(calibratedRed: 1, green: 0.48, blue: 0.14, alpha: 0).cgColor
        ] as CFArray,
        locations: [0, 1]
    )!
    let center = CGPoint(x: dimension * 0.5, y: dimension * 0.52)
    context.drawRadialGradient(
        glow,
        startCenter: center,
        startRadius: 0,
        endCenter: center,
        endRadius: dimension * 0.48,
        options: []
    )

    if let symbol = NSImage(systemSymbolName: "apple.logo", accessibilityDescription: "Apple logo") {
        let configuration = NSImage.SymbolConfiguration(pointSize: dimension * 0.62, weight: .regular)
        let configuredSymbol = symbol.withSymbolConfiguration(configuration) ?? symbol
        var proposedRect = CGRect(origin: .zero, size: configuredSymbol.size)
        if let mask = configuredSymbol.cgImage(forProposedRect: &proposedRect, context: graphics, hints: nil) {
            let maxWidth = dimension * 0.57
            let maxHeight = dimension * 0.65
            let scale = min(maxWidth / configuredSymbol.size.width, maxHeight / configuredSymbol.size.height)
            let glyphSize = CGSize(width: configuredSymbol.size.width * scale, height: configuredSymbol.size.height * scale)
            let glyphRect = CGRect(
                x: (dimension - glyphSize.width) * 0.5,
                y: (dimension - glyphSize.height) * 0.5 + dimension * 0.015,
                width: glyphSize.width,
                height: glyphSize.height
            )
            context.saveGState()
            context.clip(to: glyphRect, mask: mask)
            context.setFillColor(NSColor.white.cgColor)
            context.fill(glyphRect)
            context.restoreGState()
        }
    }

    context.addPath(backgroundPath)
    context.setStrokeColor(NSColor.white.withAlphaComponent(0.14).cgColor)
    context.setLineWidth(max(1, dimension * 0.006))
    context.strokePath()

    graphics.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()
    return bitmap.representation(using: .png, properties: [:])!
}
