#!/usr/bin/env swift
// Render the popover's footer SF Symbols to PNGs for the README, so the docs
// show the *actual* app glyphs instead of look-alike emoji.
//
//   swift Scripts/make-symbol-icons.swift
//
// Output: images/{panel,background,digits,language,sound,quit}.png
// Each is a white SF Symbol on a dark rounded chip, matching the in-app look.
import AppKit

let outDir = "images"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

// (SF Symbol name, output file name) — same order as the footer row.
let items: [(symbol: String, name: String)] = [
    ("macwindow.on.rectangle", "panel"),
    ("circle.lefthalf.filled", "background"),
    ("eye",                    "digits"),
    ("globe",                  "language"),
    ("speaker.wave.2.fill",    "sound"),
    ("power",                  "quit"),
]

let px = 120                      // output is px × px
let chipWhite: CGFloat = 0.13     // dark chip background
let glyphAlpha: CGFloat = 0.92    // white glyph

func tintedWhite(_ base: NSImage) -> NSImage {
    let size = base.size
    let img = NSImage(size: size)
    img.lockFocus()
    base.draw(in: NSRect(origin: .zero, size: size))
    NSColor.white.set()
    NSRect(origin: .zero, size: size).fill(using: .sourceAtop)
    img.unlockFocus()
    return img
}

for item in items {
    let cfg = NSImage.SymbolConfiguration(pointSize: 64, weight: .regular)
    guard let base = NSImage(systemSymbolName: item.symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(cfg) else {
        FileHandle.standardError.write(Data("MISSING SYMBOL: \(item.symbol)\n".utf8))
        continue
    }
    let glyph = tintedWhite(base)

    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                     isPlanar: false, colorSpaceName: .deviceRGB,
                                     bytesPerRow: 0, bitsPerPixel: 0),
          let ctx = NSGraphicsContext(bitmapImageRep: rep) else { continue }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx

    let full = NSRect(x: 0, y: 0, width: CGFloat(px), height: CGFloat(px))
    let radius = CGFloat(px) * 0.22
    NSColor(calibratedWhite: chipWhite, alpha: 1).setFill()
    NSBezierPath(roundedRect: full, xRadius: radius, yRadius: radius).fill()

    let target = CGFloat(px) * 0.56
    let gs = glyph.size
    let scale = min(target / gs.width, target / gs.height)
    let w = gs.width * scale, h = gs.height * scale
    let rect = NSRect(x: (CGFloat(px) - w) / 2, y: (CGFloat(px) - h) / 2, width: w, height: h)
    glyph.draw(in: rect, from: .zero, operation: .sourceOver, fraction: glyphAlpha)

    NSGraphicsContext.restoreGraphicsState()

    guard let png = rep.representation(using: .png, properties: [:]) else { continue }
    try png.write(to: URL(fileURLWithPath: "\(outDir)/\(item.name).png"))
    print("wrote \(outDir)/\(item.name).png")
}
