import AppKit

for size in [16, 32, 128, 256, 512] {
  for scale in [1, 2] {
    let n = size * scale
    let bmp = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n, bitsPerSample: 8, samplesPerPixel: 4,
      hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bmp)
    let transform = AffineTransform(scale: CGFloat(n) / 1024)
    (transform as NSAffineTransform).concat()
    let box = NSBezierPath(
      roundedRect: NSRect(x: 64, y: 64, width: 896, height: 896), xRadius: 205, yRadius: 205)
    NSGradient(
      starting: NSColor(srgbRed: 0.03, green: 0.12, blue: 0.22, alpha: 1),
      ending: NSColor(srgbRed: 0.05, green: 0.49, blue: 0.47, alpha: 1))!.draw(in: box, angle: 65)
    let shield = NSBezierPath()
    shield.move(to: NSPoint(x: 512, y: 842))
    shield.line(to: NSPoint(x: 790, y: 738))
    shield.curve(
      to: NSPoint(x: 512, y: 176), controlPoint1: NSPoint(x: 803, y: 423),
      controlPoint2: NSPoint(x: 741, y: 298))
    shield.curve(
      to: NSPoint(x: 234, y: 738), controlPoint1: NSPoint(x: 283, y: 298),
      controlPoint2: NSPoint(x: 221, y: 423))
    shield.close()
    shield.lineWidth = 48
    shield.lineJoinStyle = .round
    NSColor(srgbRed: 0.48, green: 1, blue: 0.81, alpha: 1).setStroke()
    shield.stroke()
    NSColor.white.set()
    let lock = NSBezierPath(
      roundedRect: NSRect(x: 409, y: 444, width: 206, height: 229), xRadius: 103, yRadius: 103)
    lock.lineWidth = 45
    lock.stroke()
    NSBezierPath(
      roundedRect: NSRect(x: 361, y: 359, width: 302, height: 192), xRadius: 44, yRadius: 44
    ).fill()
    NSColor(srgbRed: 0.03, green: 0.3, blue: 0.34, alpha: 1).set()
    NSBezierPath(
      roundedRect: NSRect(x: 486, y: 411, width: 52, height: 87), xRadius: 26, yRadius: 26
    ).fill()
    NSGraphicsContext.current = nil
    let suffix = scale == 1 ? "" : "@2x"
    try bmp.representation(using: .png, properties: [:])!.write(
      to: URL(fileURLWithPath: "build/Alert.iconset/icon_\(size)x\(size)\(suffix).png"))
  }
}
