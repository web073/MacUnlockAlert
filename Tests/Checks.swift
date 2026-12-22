import AppKit
import Foundation

final class Mock: URLProtocol {
  static var reply = ""
  static var multipart = false
  static var hosts = [String]()
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
  override func startLoading() {
    Mock.hosts.append(request.url!.host!)
    Mock.multipart =
      request.value(forHTTPHeaderField: "Content-Type")?.contains("multipart/form-data") == true
    client!.urlProtocol(
      self,
      didReceive: HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
      cacheStoragePolicy: .notAllowed)
    client!.urlProtocol(
      self, didLoad: Data((request.url!.host == "api.ipify.org" ? "192.0.2.1" : Self.reply).utf8))
    client!.urlProtocolDidFinishLoading(self)
  }
  override func stopLoading() {}
}
@main struct Checks {
  static func main() async throws {
    func sample(_ light: UInt8) -> Data {
      let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: 64, pixelsHigh: 64,
        bitsPerSample: 8, samplesPerPixel: 3, hasAlpha: false, isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 192, bitsPerPixel: 24)!
      memset(bitmap.bitmapData!, Int32(light), 64 * 192)
      return bitmap.representation(using: .jpeg, properties: [:])!
    }
    let dark = CapturePolicy.brightness(sample(4))
    let lit = CapturePolicy.brightness(sample(130))
    precondition(dark != nil && CapturePolicy.needsRetry(dark))
    precondition(lit != nil && !CapturePolicy.needsRetry(lit))
    precondition(CapturePolicy.needsRetry(nil))
    precondition(CapturePolicy.address([nil, "  "], fallback: "coords") == "coords")
    precondition(
      CapturePolicy.address(["Улица", "1", nil, "Город"], fallback: "coords") == "Улица, 1, Город")
    let old = try JSONEncoder().encode(Preferences())
    precondition(!String(decoding: old, as: UTF8.self).contains("useAddress"))
    let restored = try JSONDecoder().decode(Preferences.self, from: old)
    precondition(restored.useAddress == nil && restored.displaysName)
    var format = restored
    let timestamp = "22.12.2026, 19:09:41"
    let title = "Mac разблокирован паролем"
    let header = format.alertHeader(title, timestamp: timestamp)
    precondition(header == "Mac разблокирован паролем\n\nMac · 22.12.2026, 19:09:41")
    format.name = "Рабочий Mac"
    format.showName = false
    let hidden = try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(format))
    precondition(hidden.alertHeader(title, timestamp: timestamp) == title + "\n\n" + timestamp)
    format.showName = true
    precondition(
      format.alertHeader(title, timestamp: timestamp) == title + "\n\nРабочий Mac · " + timestamp)
    format.name = "   "
    precondition(format.alertHeader(title, timestamp: timestamp) == title + "\n\n" + timestamp)
    print("PASS: blank line, default, hidden, restored and empty device label")
    print("PASS: dark and normal JPEG, address fallback, legacy preferences")
    var p = Preferences()
    var d = Detector()
    let unlock = "loginwindow[1] sendNotificationOf kScreenIsUnlocked"
    let password =
      "loginwindow[1] unlockLoginKeychainFromScreenLock:pwd:] |   SecKeychainLogin returned success"
    let fail = "loginwindow[1] authFailWithMessage:numFailedAttempts:] | enter. INCORRECT password"
    func event(_ s: String, _ n: Double) -> String? {
      d.read(s, at: Date(timeIntervalSince1970: 10000 + n), options: p)
    }
    precondition(!p.enabled && !p.camera && !p.ip && !p.location)
    precondition(event("sendNotificationOf kScreenIsUnlocked", 1) == nil)
    precondition(event(unlock, 2) == nil)
    precondition(event(password, 3) == nil && event(unlock, 4) != nil)
    precondition(event(password, 6) == nil && event(unlock, 7) == nil)
    precondition(event(password, 50) == nil && event(unlock, 61) == nil)
    for i in 1...6 { precondition((event(fail, 62) != nil) == (i % 3 == 0)) }
    _ = event(fail, 63)
    _ = event(unlock, 64)
    precondition(event(fail, 65) == nil && event(fail, 66) == nil)
    p.all = true
    precondition(event(unlock, 67) != nil)
    let finger = "loginwindow[197:1] | ======== SCREENLOCK ==== APEventTouchIDMatch ========="
    let watch = "loginwindow[197:1] | ======== APEventContinuityUnlocked ========="
    p.interval = 0
    precondition(
      event(finger, 70) == nil && event(unlock, 70.21) == "Mac разблокирован по отпечатку пальца")
    precondition(
      event(watch, 72) == nil && event(unlock, 72.2) == "Mac разблокирован с помощью Apple Watch")
    precondition(event(password, 73) == nil && event(unlock, 74) == "Mac разблокирован паролем")
    precondition(
      event("loginwindow[1] APEventContinuityUnlockFailed", 75) == nil
        && event(unlock, 76) == "Mac разблокирован")
    precondition(event(watch, 77) == nil && event(unlock, 81) == "Mac разблокирован")
    precondition(
      event(finger, 82) == nil && event("loginwindow[1] kScreenIsLocked", 82.1) == nil
        && event(unlock, 83) == "Mac разблокирован")
    p.all = false
    precondition(event(watch, 84) == nil && event(unlock, 85) == nil)
    precondition(event(finger, 86) == nil && event(unlock, 87) == nil)
    precondition(p.locationLine("город") == "Локация: город" && p.testMessage.hasPrefix("Mac"))
    p.icons = true
    precondition(p.locationLine("город") == "📍 Локация: город" && p.testMessage.hasPrefix("✅"))
    precondition(event(password, 88) == nil && event(unlock, 89) == "🔓 Mac разблокирован паролем")
    print("PASS: methods, unknown, lock reset, filters, icons and location")
    let rows =
      try JSONSerialization.jsonObject(
        with: Data(#"[{"message":{"text":"/start abc","chat":{"id":123,"type":"private"}}}]"#.utf8))
      as! [Telegram.Object]
    precondition(Telegram.match(rows, code: "abc")?.0 == 123)
    precondition(Telegram.match(rows, code: "bad") == nil)
    precondition(
      Telegram.match(
        [["message": ["text": "/start abc", "chat": ["id": Int64(123), "type": "group"]]]],
        code: "abc") == nil)
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Mock.self]
    let geoSession = URLSession(configuration: config)
    Mock.reply = #"{"success":true,"ip":"192.0.2.2","city":"Берлин","country":"Германия"}"#
    let found = await NetworkLocation.lookup(region: true, session: geoSession)
    precondition(found == "IP: 192.0.2.2\nБерлин, Германия" && Mock.hosts == ["ipwho.is"])
    Mock.hosts = []
    Mock.reply = #"{"success":false}"#
    let fallback = await NetworkLocation.lookup(region: true, session: geoSession)
    precondition(fallback == "IP: 192.0.2.1" && Mock.hosts == ["ipwho.is", "api.ipify.org"])
    Mock.hosts = []
    let plain = await NetworkLocation.lookup(region: false, session: geoSession)
    precondition(plain == "IP: 192.0.2.1" && Mock.hosts == ["api.ipify.org"])
    print("PASS: IP city and country, fallback and disabled lookup")
    let api = Telegram(
      token: "1:" + String(repeating: "A", count: 30), session: URLSession(configuration: config))
    Mock.reply = #"{"ok":false}"#
    do {
      try await api.send(123, "test")
      fatalError()
    } catch Issue.rejected {}
    Mock.reply = #"{"ok":true,"result":{}}"#
    try await api.send(123, "test")
    precondition(!Mock.multipart)
    try await api.send(123, "test", Data([1]))
    precondition(Mock.multipart)
    print("PASS: detector, preferences, private pairing, Telegram errors, text and photo requests")
  }
}
