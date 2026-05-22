#!/usr/bin/env swift
//
// Renders the brutalist app icon: green SF Symbol `radio.fill` on a black
// squircle, matching the menu-bar icon style.
// Run from repo root: `swift scripts/generate-icon.swift`
//

import Cocoa
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let outputDir = "App/Resources/Assets.xcassets/AppIcon.appiconset"

// (pointSize, scale, filename) — must match AppIcon.appiconset/Contents.json
let sizes: [(Int, Int, String)] = [
    (16, 1, "icon_16x16.png"),
    (16, 2, "icon_16x16@2x.png"),
    (32, 1, "icon_32x32.png"),
    (32, 2, "icon_32x32@2x.png"),
    (128, 1, "icon_128x128.png"),
    (128, 2, "icon_128x128@2x.png"),
    (256, 1, "icon_256x256.png"),
    (256, 2, "icon_256x256@2x.png"),
    (512, 1, "icon_512x512.png"),
    (512, 2, "icon_512x512@2x.png"),
]

func drawIcon(pixelSize: Int) -> CGImage? {
    let size = pixelSize
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: size, height: size,
        bitsPerComponent: 8, bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    // 1. Squircle background #0c0c0c, 22.37% corner radius (matches macOS app icon mask).
    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    let radius = CGFloat(size) * 0.2237
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.addPath(path)
    ctx.setFillColor(red: 0.047, green: 0.047, blue: 0.047, alpha: 1.0)
    ctx.fillPath()

    // 2. Green `radio.fill` SF Symbol centered.
    // Target ~58% of icon size for the symbol — leaves brutalist breathing room.
    let symbolPointSize = CGFloat(size) * 0.58
    let config = NSImage.SymbolConfiguration(pointSize: symbolPointSize, weight: .medium)
    let green = NSColor(red: 0, green: 1, blue: 0, alpha: 1)
    guard let baseSymbol = NSImage(systemSymbolName: "radio.fill", accessibilityDescription: nil)?
            .withSymbolConfiguration(config) else {
        return nil
    }
    // Tint the symbol to brutal green.
    let tinted = NSImage(size: baseSymbol.size, flipped: false) { rect in
        green.set()
        rect.fill(using: .sourceOver)
        baseSymbol.draw(in: rect, from: .zero, operation: .destinationIn, fraction: 1.0)
        return true
    }

    let symbolSize = tinted.size
    let symbolRect = CGRect(
        x: (CGFloat(size) - symbolSize.width) / 2,
        y: (CGFloat(size) - symbolSize.height) / 2,
        width: symbolSize.width,
        height: symbolSize.height
    )

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    tinted.draw(in: symbolRect, from: .zero, operation: .sourceOver, fraction: 1.0)
    NSGraphicsContext.restoreGraphicsState()

    return ctx.makeImage()
}

func writePNG(_ image: CGImage, to path: String) {
    let url = URL(fileURLWithPath: path)
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Failed to create CGImageDestination for \(path)")
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        fatalError("Failed to finalize PNG for \(path)")
    }
}

let fm = FileManager.default
try? fm.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

for (point, scale, filename) in sizes {
    let pixels = point * scale
    guard let img = drawIcon(pixelSize: pixels) else {
        print("Failed to render \(filename)")
        continue
    }
    let path = "\(outputDir)/\(filename)"
    writePNG(img, to: path)
    print("Wrote \(filename) at \(pixels)×\(pixels)")
}

print("Done.")
