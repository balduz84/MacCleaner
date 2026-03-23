#!/usr/bin/env swift
// make_icon.swift – genera Support/AppIcon.icns partendo dall'SVG vettoriale.
// Eseguito automaticamente da run.sh se non esiste già l'icns.

import AppKit
import Foundation

// MARK: - Disegna icona a una data dimensione

func makeIconImage(size: CGFloat) -> NSImage {
    let img = NSImage(size: NSSize(width: size, height: size))
    img.lockFocus()

    guard let ctx = NSGraphicsContext.current?.cgContext else { img.unlockFocus(); return img }

    let s = size / 24.0   // fattore di scala (viewBox SVG = 24×24)

    // ── Sfondo macOS (rounded rect, gradiente blu→viola) ───────────────────
    let corner = size * 0.22
    let bg = CGPath(roundedRect: CGRect(x: 0, y: 0, width: size, height: size),
                    cornerWidth: corner, cornerHeight: corner, transform: nil)
    let cs = CGColorSpaceCreateDeviceRGB()
    let gradient = CGGradient(
        colorsSpace: cs,
        colors: [CGColor(red: 0.18, green: 0.48, blue: 0.98, alpha: 1),
                 CGColor(red: 0.48, green: 0.18, blue: 0.92, alpha: 1)] as CFArray,
        locations: [0.0, 1.0])!

    ctx.saveGState()
    ctx.addPath(bg)
    ctx.clip()
    ctx.drawLinearGradient(gradient,
                           start: CGPoint(x: 0, y: size),
                           end: CGPoint(x: size, y: 0),
                           options: [])
    ctx.restoreGState()

    // ── Trasformazione coordinate: SVG=Y↓, CG=Y↑ ─────────────────────────
    // Applichiamo flipping+scaling una volta sola
    ctx.saveGState()
    ctx.translateBy(x: 0, y: size)
    ctx.scaleBy(x: s, y: -s)

    // ── Path principale (fill-rule evenodd) ──────────────────────────────
    // Cerchio esterno: centro (12, 11.75) r=10
    // Body-circle (buco): centro (12, 8.75) r=3.75
    // Barra verticale (buco evenodd invertito): capsule (11.25, 15.75)–(12.75, 17.75)
    let mainPath = CGMutablePath()

    // Cerchio esterno (approssimato con bezier come fa SVG)
    mainPath.addEllipse(in: CGRect(x: 2, y: 1.75, width: 20, height: 20))

    // Body circle (evenodd crea buco)
    mainPath.addEllipse(in: CGRect(x: 8.25, y: 5.0, width: 7.5, height: 7.5))

    // Capsule/barra verticale (buco)
    let barRect = CGRect(x: 11.25, y: 15.75, width: 1.5, height: 2.0)
    mainPath.addRoundedRect(in: barRect, cornerWidth: 0.75, cornerHeight: 0.75)

    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.addPath(mainPath)
    ctx.fillPath(using: .evenOdd)

    // ── Cerchio testa (pieno, sopra al fill principale) ───────────────────
    let headPath = CGMutablePath()
    headPath.addEllipse(in: CGRect(x: 9.75, y: 6.5, width: 4.5, height: 4.5))
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.addPath(headPath)
    ctx.fillPath()

    // ── Link/catena sinistra (opacity 0.5) ──────────────────────────────
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.55))

    let leftLink = CGMutablePath()
    leftLink.move(to: CGPoint(x: 7.559, y: 19.427))
    leftLink.addLine(to: CGPoint(x: 8.559, y: 20.545))
    leftLink.addLine(to: CGPoint(x: 8.0, y: 21.045))
    // arco a3.75 3.75 → piccolo cerchio: centro approssimato
    leftLink.addArc(center: CGPoint(x: 5.0, y: 18.295),
                    radius: 3.75, startAngle: 0.38, endAngle: 2.0, clockwise: false)
    leftLink.addLine(to: CGPoint(x: 5.5, y: 17.735))
    leftLink.addLine(to: CGPoint(x: 6.618, y: 18.736))
    leftLink.closeSubpath()
    ctx.addPath(leftLink)
    ctx.fillPath()

    // ── Link/catena destra (opacity 0.5) ─────────────────────────────────
    let rightLink = CGMutablePath()
    rightLink.move(to: CGPoint(x: 16.441, y: 19.427))
    rightLink.addLine(to: CGPoint(x: 15.441, y: 20.545))
    rightLink.addLine(to: CGPoint(x: 16.0, y: 21.045))
    rightLink.addArc(center: CGPoint(x: 19.0, y: 18.295),
                     radius: 3.75, startAngle: 2.76, endAngle: 0.95, clockwise: true)
    rightLink.addLine(to: CGPoint(x: 18.5, y: 17.735))
    rightLink.addLine(to: CGPoint(x: 17.382, y: 18.736))
    rightLink.closeSubpath()
    ctx.addPath(rightLink)
    ctx.fillPath()

    ctx.restoreGState()

    img.unlockFocus()
    return img
}

// MARK: - Salva PNG

func saveAsPNG(_ image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation,
          let bmp = NSBitmapImageRep(data: tiff),
          let png = bmp.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "Icon", code: 1, userInfo: [NSLocalizedDescriptionKey: "PNG conversion failed"])
    }
    try png.write(to: url)
}

// MARK: - Genera iconset + icns

let scriptURL  = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
let supportDir = scriptURL.appendingPathComponent("Support")
let iconsetDir = supportDir.appendingPathComponent("AppIcon.iconset")
let icnsPath   = supportDir.appendingPathComponent("AppIcon.icns")

let fm = FileManager.default
try? fm.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

// Tutte le dimensioni necessarie per macOS
let sizes: [(name: String, size: CGFloat)] = [
    ("icon_16x16",      16),
    ("icon_16x16@2x",   32),
    ("icon_32x32",      32),
    ("icon_32x32@2x",   64),
    ("icon_128x128",    128),
    ("icon_128x128@2x", 256),
    ("icon_256x256",    256),
    ("icon_256x256@2x", 512),
    ("icon_512x512",    512),
    ("icon_512x512@2x", 1024),
]

print("🎨  Generazione icone…")
for entry in sizes {
    let img = makeIconImage(size: entry.size)
    let dest = iconsetDir.appendingPathComponent("\(entry.name).png")
    try saveAsPNG(img, to: dest)
    print("   ✓ \(entry.name).png (\(Int(entry.size))px)")
}

// Converti iconset → icns
print("📦  Creazione AppIcon.icns…")
let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["--convert", "icns", "--output", icnsPath.path, iconsetDir.path]
try proc.run()
proc.waitUntilExit()

if proc.terminationStatus == 0 {
    print("✅  AppIcon.icns creato: \(icnsPath.path)")
    // Pulisci iconset temporaneo
    try? fm.removeItem(at: iconsetDir)
} else {
    print("⚠️  iconutil ha restituito \(proc.terminationStatus)")
}
