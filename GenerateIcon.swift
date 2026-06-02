import Cocoa

let size = CGSize(width: 1024, height: 1024)
let image = NSImage(size: size)

image.lockFocus()

guard let context = NSGraphicsContext.current?.cgContext else {
    print("Failed to get context")
    exit(1)
}

// 1. Draw Gradient Background
let colorSpace = CGColorSpaceCreateDeviceRGB()
let colors = [
    NSColor(red: 0.40, green: 0.70, blue: 1.0, alpha: 1.0).cgColor,   // Bright Light Blue
    NSColor(red: 0.65, green: 0.35, blue: 1.0, alpha: 1.0).cgColor,   // Vibrant Purple
    NSColor(red: 0.50, green: 0.15, blue: 0.95, alpha: 1.0).cgColor   // Deep Indigo
] as CFArray

let locations: [CGFloat] = [0.0, 0.55, 1.0]
if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) {
    let startPoint = CGPoint(x: 0, y: 1024) // Top left (in macOS flipped coords? No, macOS origin is bottom-left)
    let endPoint = CGPoint(x: 1024, y: 0) // Bottom right
    
    // Fill bounds
    context.drawLinearGradient(gradient, start: startPoint, end: endPoint, options: [])
}

// 2. Draw SF Symbol
let config = NSImage.SymbolConfiguration(pointSize: 450, weight: .light)
if let symbol = NSImage(systemSymbolName: "waveform.path.ecg", accessibilityDescription: nil)?.withSymbolConfiguration(config) {
    // Tint white
    let tintedSymbol = NSImage(size: symbol.size)
    tintedSymbol.lockFocus()
    symbol.draw(at: .zero, from: .zero, operation: .sourceOver, fraction: 1.0)
    NSColor.white.set()
    let imageRect = NSRect(origin: .zero, size: symbol.size)
    imageRect.fill(using: .sourceAtop)
    tintedSymbol.unlockFocus()
    
    // Draw centered
    let x = (size.width - symbol.size.width) / 2
    let y = (size.height - symbol.size.height) / 2
    tintedSymbol.draw(in: NSRect(x: x, y: y, width: symbol.size.width, height: symbol.size.height))
} else {
    print("Failed to load symbol")
}

image.unlockFocus()

// Save to PNG
if let tiffData = image.tiffRepresentation,
   let bitmapImage = NSBitmapImageRep(data: tiffData),
   let pngData = bitmapImage.representation(using: .png, properties: [:]) {
    let url = URL(fileURLWithPath: "icon_1024.png")
    try? pngData.write(to: url)
    print("Saved to \(url.path)")
}
