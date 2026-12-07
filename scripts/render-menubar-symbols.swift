#!/usr/bin/env swift
// Renders the four SF Symbols Netbar shows in the menu bar (Connection.symbol in
// Sources/Netbar/main.swift) to PNGs for the project site and the social preview, so the
// pictures show the app's real icons without launching it or screenshotting a screen.
//   scripts/render-menubar-symbols.swift [out-dir]   default: docs/images/menubar
// Each PNG is black on transparent, like a menu bar template image, at @4x (so it stays
// sharp when shown larger): a 24x22 pt canvas (96x88 px, about one menu bar item) with the
// symbol centered at its default size, the size Netbar draws it at. Pages invert them for
// dark backgrounds. Run it on a Mac after changing a symbol in main.swift; SF Symbols can
// change between macOS releases.
import AppKit

let symbols = [
    "ethernet": "cable.connector.horizontal",
    "wifi": "wifi",
    "other": "network",
    "offline": "wifi.slash",
]

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let out = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : root.appendingPathComponent("docs/images/menubar")
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

let canvas = NSSize(width: 24, height: 22)
let scale: CGFloat = 4

for (file, name) in symbols.sorted(by: { $0.key < $1.key }) {
    guard let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil) else {
        FileHandle.standardError.write(Data("No SF Symbol named \(name)\n".utf8))
        exit(1)
    }
    guard symbol.size.width <= canvas.width, symbol.size.height <= canvas.height else {
        FileHandle.standardError.write(Data("\(name) is \(symbol.size), bigger than the canvas\n".utf8))
        exit(1)
    }
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(canvas.width * scale), pixelsHigh: Int(canvas.height * scale),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    bitmap.size = canvas
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let origin = NSPoint(x: (canvas.width - symbol.size.width) / 2, y: (canvas.height - symbol.size.height) / 2)
    symbol.draw(in: NSRect(origin: origin, size: symbol.size))
    // Paint whatever the symbol covers solid black, keeping its anti-aliased alpha.
    NSColor.black.set()
    NSRect(origin: .zero, size: canvas).fill(using: .sourceIn)
    NSGraphicsContext.restoreGraphicsState()
    let url = out.appendingPathComponent("\(file).png")
    try bitmap.representation(using: .png, properties: [:])!.write(to: url)
    print("\(name) -> \(url.path) (\(symbol.size.width)x\(symbol.size.height) pt)")
}
