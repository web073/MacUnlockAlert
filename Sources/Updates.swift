import Combine
import Foundation

struct Release: Decodable {
  let tag_name: String
  let draft: Bool
  let prerelease: Bool
  static let installed =
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.8"
  static let page = URL(string: "https://github.com/web073/MacUnlockAlert/releases/latest")!

  static func parts(_ value: String) -> [Int]? {
    let fields = value.split(separator: ".", omittingEmptySubsequences: false)
    guard fields.count == 3,
      fields.allSatisfy({
        !$0.isEmpty && $0.utf8.allSatisfy { (48...57).contains($0) } && Int($0) != nil
      })
    else { return nil }
    return fields.compactMap { Int($0) }
  }

  static func newer(_ tag: String, than installed: String) throws -> String? {
    let version = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
    guard let remote = parts(version), let local = parts(installed) else {
      throw URLError(.cannotParseResponse)
    }
    return local.lexicographicallyPrecedes(remote) ? version : nil
  }

  static func check(session: URLSession, installed: String = installed) async throws -> String? {
    var request = URLRequest(
      url: URL(string: "https://api.github.com/repos/web073/MacUnlockAlert/releases/latest")!,
      cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 12)
    request.setValue("MacUnlockAlert", forHTTPHeaderField: "User-Agent")
    let (data, response) = try await session.data(for: request)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else {
      throw URLError(.badServerResponse)
    }
    let release = try JSONDecoder().decode(Self.self, from: data)
    guard !release.draft, !release.prerelease else { throw URLError(.badServerResponse) }
    return try newer(release.tag_name, than: installed)
  }
}

@MainActor final class Updates: ObservableObject {
  @Published private(set) var available: String?
  @Published private(set) var checking = false
  @Published private var successful: Bool?
  var message: String {
    guard let successful else { return "" }
    if successful {
      return available == nil ? L("Установлена актуальная версия", "You’re up to date") : ""
    }
    return L(
      "Не удалось проверить обновления. Попробуйте позже.",
      "Could not check for updates. Try again later.")
  }
  @Published var automatic: Bool {
    didSet {
      defaults.set(automatic, forKey: "automaticUpdates")
      if automatic { checkIfDue() }
    }
  }
  private let defaults: UserDefaults
  private let session: URLSession

  init(
    defaults: UserDefaults = .standard, session: URLSession = URLSession(configuration: .ephemeral)
  ) {
    self.defaults = defaults
    self.session = session
    automatic = defaults.object(forKey: "automaticUpdates") as? Bool ?? true
    if let version = defaults.string(forKey: "availableVersion") {
      available = try? Release.newer(version, than: Release.installed)
    }
  }

  func checkIfDue(now: Date = Date()) {
    guard automatic else { return }
    if let last = defaults.object(forKey: "lastUpdateCheck") as? Date,
      (0..<86400).contains(now.timeIntervalSince(last))
    {
      return
    }
    check()
  }

  func check() {
    guard !checking else { return }
    checking = true
    successful = nil
    Task {
      defer { checking = false }
      do {
        available = try await Release.check(session: session)
        defaults.set(available, forKey: "availableVersion")
        defaults.set(Date(), forKey: "lastUpdateCheck")
        successful = true
      } catch {
        successful = false
      }
    }
  }
}
