import CoreGraphics
import Foundation
import ImageIO

enum CapturePolicy {
  static let warmUp = 1.2
  static let retryDelay = 0.8
  static func brightness(_ data: Data?) -> Double? {
    guard let data, let source = CGImageSourceCreateWithData(data as CFData, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { return nil }
    var samples = [UInt8](repeating: 0, count: 32 * 32)
    return samples.withUnsafeMutableBytes { raw -> Double? in
      guard
        let ctx = CGContext(
          data: raw.baseAddress, width: 32, height: 32,
          bitsPerComponent: 8, bytesPerRow: 32, space: CGColorSpaceCreateDeviceGray(),
          bitmapInfo: CGImageAlphaInfo.none.rawValue)
      else { return nil }
      ctx.interpolationQuality = .high
      ctx.draw(image, in: CGRect(x: 0, y: 0, width: 32, height: 32))
      return Double(raw.reduce(0) { $0 + Int($1) }) / Double(raw.count)
    }
  }
  static func needsRetry(_ value: Double?) -> Bool { (value ?? 0) < 12 }
  static func address(_ parts: [String?], fallback: String) -> String {
    let line = parts.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
      .filter { !$0.isEmpty }.joined(separator: ", ")
    return line.isEmpty ? fallback : line
  }
}
