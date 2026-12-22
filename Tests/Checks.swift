import AppKit
import Foundation

final class Mock: URLProtocol {
  static var status = 200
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
        url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!,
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
    for i in 1...6 {
      let expected = [3: "3 неверных ввода пароля", 6: "6 неверных вводов пароля"]
      precondition(event(fail, 62) == expected[i])
    }
    for n in [1, 21, 101] { precondition(p.failureTitle(n) == "\(n) неверный ввод пароля") }
    for n in [2, 4, 23] { precondition(p.failureTitle(n) == "\(n) неверных ввода пароля") }
    for n in [5, 10, 11, 12, 14, 111] {
      precondition(p.failureTitle(n) == "\(n) неверных вводов пароля")
    }
    var en = p
    Language.english = true
    en.icons = true
    en.threshold = 1
    var english = Detector()
    precondition(english.read(fail, at: Date(), options: en) == "⚠️ 1 incorrect password attempt")
    precondition(en.failureTitle(3) == "3 incorrect password attempts")
    _ = english.read(password, at: Date(), options: en)
    precondition(english.read(unlock, at: Date(), options: en) == "🔓 Mac unlocked with a password")
    precondition(en.locationLine("London") == "📍 Location: London")
    precondition(
      en.testMessage.contains("connection test") && Issue.network.message.contains("No response"))
    Language.english = false
    print("PASS: Russian and English titles")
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
    let newer = try Release.newer("v0.1.10", than: "0.1.9")
    precondition(newer == "0.1.10")
    for tag in ["v0.1.8", "0.1.7"] {
      let older = try Release.newer(tag, than: "0.1.8")
      precondition(older == nil)
    }
    Mock.hosts = []
    let stable = #"{"tag_name":"v9.0.0","draft":false,"prerelease":false}"#
    Mock.reply = stable
    let suite = UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    precondition(Language.initial(defaults: defaults, preferred: ["en-US"]))
    precondition(!Language.initial(defaults: defaults, preferred: ["ru-RU"]))
    defaults.set(Data(), forKey: "options")
    precondition(!Language.initial(defaults: defaults, preferred: ["en-US"]))
    defaults.set(true, forKey: Language.key)
    precondition(Language.initial(defaults: defaults, preferred: ["ru-RU"]))
    let updates = Updates(defaults: defaults, session: geoSession)
    precondition(updates.automatic)
    updates.automatic = false
    updates.checkIfDue()
    precondition(!updates.checking)
    updates.check()
    updates.check()
    while updates.checking { await Task.yield() }
    precondition(updates.available == "9.0.0" && Mock.hosts == ["api.github.com"])
    updates.automatic = true
    let next = Updates(defaults: defaults, session: geoSession)
    next.checkIfDue()
    precondition(!next.checking && !updates.checking && next.available == "9.0.0")
    Mock.status = 403
    next.checkIfDue(now: Date().addingTimeInterval(86401))
    precondition(next.checking)
    while next.checking { await Task.yield() }
    precondition(!next.message.isEmpty && next.available == "9.0.0")
    Mock.status = 200
    for invalid in [
      "{}", stable.replacingOccurrences(of: "9.0.0", with: "9.0.0-beta"),
      #"{"tag_name":"v9.0.0","draft":true,"prerelease":false}"#,
      #"{"tag_name":"v9.0.0","draft":false,"prerelease":true}"#,
    ] {
      Mock.reply = invalid
      do {
        _ = try await Release.check(session: geoSession)
        fatalError("Invalid release")
      } catch {}
    }
    print("PASS: GitHub versions, daily checks, manual override, cache and errors")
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
