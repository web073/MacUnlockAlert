import AppKit

func paint(_ hex: Int, _ a: Double = 1) -> NSColor {
  NSColor(
    srgbRed: Double(hex >> 16) / 255, green: Double((hex >> 8) & 255) / 255,
    blue: Double(hex & 255) / 255, alpha: a)
}

for scale in [1, 2] {
  let bmp = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: 680 * scale, pixelsHigh: 400 * scale,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bmp)
  (AffineTransform(scale: CGFloat(scale)) as NSAffineTransform).concat()
  let rect = NSRect(x: 0, y: 0, width: 680, height: 400)
  NSGradient(colors: [paint(0xe4faf4), paint(0xf6fafc), paint(0xe3f1fa)])!.draw(in: rect, angle: 24)
  for i in 0..<18 {
    let r = CGFloat(60 + i * 9)
    for (x, y) in [(-55, 359), (735, 36)] {
      let path = NSBezierPath(
        ovalIn: NSRect(x: CGFloat(x) - r, y: CGFloat(y) - r, width: 2 * r, height: 2 * r))
      paint(0x10887b, 0.12).setStroke()
      path.lineWidth = 0.75
      path.stroke()
    }
  }
  func label(_ name: String, _ y: CGFloat, _ size: CGFloat, _ weight: NSFont.Weight, _ color: Int) {
    let font = NSFont.systemFont(ofSize: size, weight: weight)
    let line = NSAttributedString(
      string: name, attributes: [.font: font, .foregroundColor: paint(color)])
    line.draw(at: NSPoint(x: 340 - line.size().width / 2, y: 400 - y - line.size().height / 2))
  }
  label("Mac Unlock Alert", 32, 29, .bold, 0x10333d)
  label("Перетащите приложение в папку «Программы»", 68, 16, .medium, 0x355766)
  label("Drag the app to Applications", 90, 15, .medium, 0x355766)
  for x in [166, 514] {
    let path = NSBezierPath(
      roundedRect: NSRect(x: x - 108, y: 112, width: 216, height: 174), xRadius: 32, yRadius: 32)
    paint(0xffffff, 0.77).setFill()
    path.fill()
    paint(0xffffff).setStroke()
    path.stroke()
  }
  let arrow = NSBezierPath()
  arrow.move(to: NSPoint(x: 306, y: 214))
  arrow.line(to: NSPoint(x: 373, y: 214))
  arrow.move(to: NSPoint(x: 357, y: 230))
  arrow.line(to: NSPoint(x: 373, y: 214))
  arrow.line(to: NSPoint(x: 357, y: 198))
  arrow.lineCapStyle = .round
  arrow.lineJoinStyle = .round
  arrow.lineWidth = 5
  paint(0x098071).setStroke()
  arrow.stroke()
  label("После копирования откройте Mac Unlock Alert из «Программ»", 304, 14, .regular, 0x466471)
  label("Then open Mac Unlock Alert from Applications", 324, 13, .regular, 0x466471)
  NSGraphicsContext.current = nil
  let suffix = scale == 1 ? "" : "@2x"
  try bmp.representation(using: .png, properties: [:])!.write(
    to: URL(fileURLWithPath: "build/Install\(suffix).png"))
}
