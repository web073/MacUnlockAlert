import Foundation
import Security

struct Preferences: Codable {
  var name = "Mac"
  // Existing preferences predate the visibility switch and included the name.
  var showName: Bool?
  var displaysName: Bool { showName ?? true }

  func alertHeader(_ title: String, timestamp: String) -> String {
    let label = name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60)
    let prefix = displaysName && !label.isEmpty ? String(label) + " · " : ""
    return title + "\n\n" + prefix + timestamp
  }

  var all = false, failures = true, threshold = 3, interval = 30
  var camera = false, location = false, ip = false, battery = false
  var useAddress: Bool?
  func failureTitle(_ count: Int) -> String {
    if Language.english {
      return "\(count) incorrect password " + (count == 1 ? "attempt" : "attempts")
    }
    let words: String
    switch (count % 100, count % 10) {
    case (11...14, _): words = "неверных вводов"
    case (_, 1): words = "неверный ввод"
    case (_, 2...4): words = "неверных ввода"
    default: words = "неверных вводов"
    }
    return "\(count) \(words) пароля"
  }
  var icons: Bool?
  var ipRegion: Bool?
  func icon(_ symbol: String) -> String { icons == true ? symbol + " " : "" }
  func locationLine(_ location: String) -> String {
    icon("📍") + L("Локация: ", "Location: ") + location
  }
  var testMessage: String {
    icon("✅") + L("Mac Unlock Alert — проверка связи", "Mac Unlock Alert — connection test")
  }
  var enabled = false
}

struct Detector {
  enum Method: String {
    case password = " паролем"
    case touch = " по отпечатку пальца"
    case watch = " с помощью Apple Watch"
  }
  var match: (Method, Date)?
  var last: Date?
  var failures = 0
  mutating func read(_ line: String, at now: Date, options p: Preferences) -> String? {
    guard line.contains("loginwindow[") else { return nil }
    if line.contains("authFailWithMessage:numFailedAttempts:]"), line.contains("INCORRECT password")
    {
      match = nil
      failures += 1
      if p.failures && failures % max(1, p.threshold) == 0 {
        return p.icon("⚠️") + p.failureTitle(failures)
      }
    } else if line.contains("unlockLoginKeychainFromScreenLock"),
      line.contains("SecKeychainLogin returned success")
    {
      match = (.password, now)
    } else if line.contains("SCREENLOCK"), line.contains("APEventTouchIDMatch") {
      match = (.touch, now)
    } else if line.contains("APEventContinuityUnlocked") {
      match = (.watch, now)
    } else if line.contains("kScreenIsLocked") {
      match = nil
    } else if line.contains("sendNotificationOf kScreenIsUnlocked") {
      failures = 0
      let method: Method? = match.flatMap { kind, stamp in
        let limit: Double = kind == .password ? 10 : 3
        return (0...limit).contains(now.timeIntervalSince(stamp)) ? kind : nil
      }
      match = nil
      guard p.all || method == .password,
        now.timeIntervalSince(last ?? .distantPast) >= Double(p.interval)
      else { return nil }
      last = now
      if Language.english {
        let suffix: String
        switch method {
        case .password: suffix = " with a password"
        case .touch: suffix = " with Touch ID"
        case .watch: suffix = " with Apple Watch"
        case nil: suffix = ""
        }
        return p.icon("🔓") + "Mac unlocked" + suffix
      }
      return p.icon("🔓") + "Mac разблокирован" + (method?.rawValue ?? "")
    }
    return nil
  }
}

struct Account: Codable, Equatable {
  let token: String
  let chat: Int64
  let bot: String
}
enum Vault {
  static var query: [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "app.macunlockalert.telegram.v1",
      kSecAttrAccount as String: "personal",
    ]
  }
  static func load() throws -> Account? {
    var q = query
    q[kSecReturnData as String] = true
    var item: CFTypeRef?
    let status = SecItemCopyMatching(q as CFDictionary, &item)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess, let d = item as? Data else { throw Issue.vault }
    return try JSONDecoder().decode(Account.self, from: d)
  }
  static func save(_ account: Account?) throws {
    guard let account else {
      let code = SecItemDelete(query as CFDictionary)
      guard code == errSecSuccess || code == errSecItemNotFound else { throw Issue.vault }
      return
    }
    let value = [kSecValueData as String: try JSONEncoder().encode(account)]
    var code = SecItemUpdate(query as CFDictionary, value as CFDictionary)
    if code == errSecItemNotFound {
      code = SecItemAdd(query.merging(value) { $1 } as CFDictionary, nil)
    }
    guard code == errSecSuccess else { throw Issue.vault }
  }
}
enum Issue: Error {
  case vault, token, busy, network, rejected, expired
  var message: String {
    switch self {
    case .vault:
      return L(
        "Нет доступа к Связке ключей. Проверьте разрешения.",
        "Keychain access denied. Check permissions.")
    case .token: return L("Проверьте токен от @BotFather.", "Check your token from @BotFather.")
    case .busy:
      return L(
        "Бот уже используется. Создайте отдельного бота.",
        "This bot is already in use. Create a dedicated bot.")
    case .network:
      return L(
        "Нет ответа от Telegram. Проверьте подключение.",
        "No response from Telegram. Check your connection.")
    case .rejected:
      return L(
        "Telegram отклонил сообщение. Проверьте бота и чат.",
        "Telegram rejected the message. Check the bot and chat.")
    case .expired:
      return L(
        "Время привязки истекло. Создайте новую ссылку.", "This link has expired. Create a new one."
      )
    }
  }
}
struct Telegram {
  let token: String
  var session: URLSession = .shared
  typealias Object = [String: Any]
  func call(_ method: String, _ fields: Object = [:], photo: Data? = nil) async throws -> Any {
    guard token.range(of: "^[0-9]+:[A-Za-z0-9_-]{20,}$", options: .regularExpression) != nil,
      let url = URL(string: "https://api.telegram.org/bot\(token)/\(method)")
    else { throw Issue.token }
    var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 22)
    req.httpMethod = "POST"
    if let photo {
      let b = UUID().uuidString
      req.setValue("multipart/form-data; boundary=\(b)", forHTTPHeaderField: "Content-Type")
      var body = Data()
      func add(_ s: String) { body.append(Data(s.utf8)) }
      for (key, value) in fields {
        add("--\(b)\r\nContent-Disposition: form-data; name=\"\(key)\"\r\n\r\n\(value)\r\n")
      }
      add(
        "--\(b)\r\nContent-Disposition: form-data; name=\"photo\"; filename=\"event.jpg\"\r\nContent-Type: image/jpeg\r\n\r\n"
      )
      body.append(photo)
      add("\r\n--\(b)--\r\n")
      req.httpBody = body
    } else {
      req.setValue("application/json", forHTTPHeaderField: "Content-Type")
      req.httpBody = try JSONSerialization.data(withJSONObject: fields)
    }
    let (data, response) = try await session.data(for: req)
    let code = (response as? HTTPURLResponse)?.statusCode
    if code == 401 || code == 404 { throw Issue.token }
    if code == 409 { throw Issue.busy }
    guard let json = try? JSONSerialization.jsonObject(with: data) as? Object else {
      throw Issue.network
    }
    guard code == 200, json["ok"] as? Bool == true, let result = json["result"] else {
      throw Issue.rejected
    }
    return result
  }
  static func match(_ updates: [Object], code: String) -> (Int64, String)? {
    for u in updates {
      guard let m = u["message"] as? Object, m["text"] as? String == "/start " + code,
        let c = m["chat"] as? Object, c["type"] as? String == "private",
        let id = c["id"] as? Int64, id > 0
      else { continue }
      return (id, c["first_name"] as? String ?? "Telegram")
    }
    return nil
  }
  func send(_ id: Int64, _ text: String, _ photo: Data? = nil) async throws {
    _ = try await call(
      photo == nil ? "sendMessage" : "sendPhoto",
      ["chat_id": id, photo == nil ? "text" : "caption": text], photo: photo)
  }
}
