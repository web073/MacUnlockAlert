import Darwin
import Foundation

struct NetworkLocation: Decodable {
  let ip: String
  let success: Bool
  let city: String?
  let country: String?

  static func valid(_ ip: String) -> Bool {
    guard ip.utf8.count < 46, !ip.utf8.contains(0) else { return false }
    var addr = in6_addr()
    return inet_pton(AF_INET, ip, &addr) == 1 || inet_pton(AF_INET6, ip, &addr) == 1
  }

  static func lookup(region: Bool, english: Bool = false, session: URLSession = .shared) async
    -> String?
  {
    func fetch(_ url: String) async -> Data? {
      let request = URLRequest(
        url: URL(string: url)!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 4)
      guard let (data, response) = try? await session.data(for: request),
        (response as? HTTPURLResponse)?.statusCode == 200
      else { return nil }
      return data
    }
    if region,
      let data = await fetch(
        "https://ipwho.is/?lang=\(english ? "en" : "ru")&fields=success,ip,city,country"),
      let place = try? JSONDecoder().decode(Self.self, from: data), place.success, valid(place.ip)
    {
      let names = [place.city, place.country].compactMap {
        $0?.trimmingCharacters(in: .whitespacesAndNewlines)
      }
      .filter {
        !$0.isEmpty && $0.count <= 80 && $0.rangeOfCharacter(from: .controlCharacters) == nil
      }
      return "IP: " + place.ip + (names.isEmpty ? "" : "\n" + names.joined(separator: ", "))
    }
    guard let data = await fetch("https://api.ipify.org"),
      let raw = String(data: data, encoding: .utf8)
    else { return nil }
    let ip = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    return valid(ip) ? "IP: " + ip : nil
  }
}
