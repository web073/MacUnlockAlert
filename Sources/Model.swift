import AVFoundation
import ServiceManagement
import SwiftUI

@MainActor final class Model: ObservableObject {
  @Published var showDock = NSApp.activationPolicy() == .regular
  func setDock(_ visible: Bool) {
    let window = NSApp.keyWindow
    guard Dock.apply(visible) else {
      notice = "Не удалось изменить видимость значка Dock."
      return
    }
    showDock = visible
    UserDefaults.standard.set(visible, forKey: Dock.key)
    DispatchQueue.main.async {
      NSApp.activate(ignoringOtherApps: true)
      window?.makeKeyAndOrderFront(nil)
    }
  }
  @Published var token = ""
  @Published var remove = false
  @Published var askCamera = false
  @Published var askLocation = false
  @Published var position = Position()
  @Published var copied = false
  @Published var preferences: Preferences {
    didSet {
      UserDefaults.standard.set(try? JSONEncoder().encode(preferences), forKey: "options")
      let revoked =
        (oldValue.camera && !preferences.camera) || (oldValue.location && !preferences.location)
        || (oldValue.useAddress == true && preferences.useAddress != true)
        || (oldValue.ipRegion == true && preferences.ipRegion != true)
        || (oldValue.ip && !preferences.ip)
      if oldValue.enabled != preferences.enabled || revoked { restart() }
    }
  }
  @Published var account: Account?
  @Published var running = false
  @Published var notice = ""
  @Published var link: URL?
  @Published var candidate: Account?
  @Published var recipient = ""
  @Published var busy = false
  @Published var events = [String]()
  @Published var pending = 0
  @Published var login = SMAppService.mainApp.status
  @Published var page = 0
  var pairing: Task<Void, Never>?
  var stream: Stream?
  var detector = Detector()
  var generation = UUID()
  var queue = [(String, Data?)]()
  var worker: Task<Void, Never>?
  var status: String {
    if account == nil { return "Нужна настройка" }
    if !preferences.enabled { return "На паузе" }
    return running ? "Наблюдение включено" : "Нет доступа к событиям"
  }
  init() {
    preferences =
      UserDefaults.standard.data(forKey: "options").flatMap {
        try? JSONDecoder().decode(Preferences.self, from: $0)
      } ?? Preferences()
    do { account = try Vault.load() } catch { notice = Issue.vault.rawValue }
    restart()
  }
  func record(_ text: String) {
    events.insert(Date().formatted(date: .omitted, time: .standard) + "   " + text, at: 0)
    events = Array(events.prefix(60))
  }
  func failure(_ e: Error) { notice = (e as? Issue ?? .network).rawValue }
  func cancel() {
    pairing?.cancel()
    pairing = nil
    candidate = nil
    link = nil
    busy = false
    notice = ""
  }
  func connect(_ token: String) {
    cancel()
    busy = true
    pairing = Task {
      do {
        let api = Telegram(token: token.trimmingCharacters(in: .whitespacesAndNewlines))
        guard let me = try await api.call("getMe") as? Telegram.Object,
          let name = me["username"] as? String
        else { throw Issue.token }
        guard let hook = try await api.call("getWebhookInfo") as? Telegram.Object,
          hook["url"] as? String == ""
        else { throw Issue.busy }
        try Task.checkCancellation()
        let code = UUID().uuidString
        link = URL(string: "https://t.me/\(name)?start=\(code)")
        let deadline = Date().addingTimeInterval(180)
        var offset: Int64 = 0
        while Date() < deadline {
          try Task.checkCancellation()
          let rows =
            try await api.call("getUpdates", ["offset": offset, "timeout": 8]) as? [Telegram.Object]
            ?? []
          try Task.checkCancellation()
          if let (id, person) = Telegram.match(rows, code: code) {
            recipient = person
            candidate = Account(token: api.token, chat: id, bot: name)
            link = nil
            busy = false
            return
          }
          if let last = rows.last?["update_id"] as? Int64 { offset = last + 1 }
        }
        throw Issue.expired
      } catch {
        if !Task.isCancelled {
          cancel()
          failure(error)
        }
      }
    }
  }
  func confirm() {
    guard let a = candidate else { return }
    do {
      try Vault.save(a)
      account = a
      cancel()
      preferences.enabled = true
      notice = "Чат подключён. Отправьте тестовое сообщение."
    } catch { failure(error) }
  }
  func disconnect() {
    do {
      try Vault.save(nil)
      cancel()
      preferences = Preferences()
      account = nil
      events = []
      page = 0
    } catch { failure(error) }
  }
  func test() {
    guard let a = account else { return }
    busy = true
    notice = "Отправляем…"
    Task {
      defer { busy = false }
      do {
        try await Telegram(token: a.token).send(a.chat, preferences.testMessage)
        notice = "Telegram принял тестовое сообщение."
        record(notice)
      } catch { failure(error) }
    }
  }
  func setLogin(_ on: Bool) {
    do {
      if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
      notice = ""
    } catch { notice = "Не удалось изменить автозапуск. Проверьте раздел «Объекты входа»." }
    login = SMAppService.mainApp.status
  }
  func restart() {
    stream?.stop()
    stream = nil
    running = false
    detector = Detector()
    generation = UUID()
    worker?.cancel()
    worker = nil
    queue = []
    pending = 0
    guard preferences.enabled, account != nil else { return }
    start(generation)
  }
  func start(_ id: UUID) {
    guard id == generation else { return }
    let source = Stream()
    stream = source
    do {
      try source.start(
        onLine: { [weak self] line in
          guard let self, self.generation == id else { return }
          let now = Date()
          if let title = self.detector.read(line, at: now, options: self.preferences) {
            self.alert(title, now, id)
          } else if line.contains("loginwindow["), line.contains("kScreenIsUnlocked") {
            self.record("Разблокировка пропущена по настройкам")
          }
        }, ended: { [weak self] in self?.retry(id) })
      running = true
      record("Чтение событий запущено")
    } catch { retry(id) }
  }
  func retry(_ id: UUID) {
    guard generation == id else { return }
    running = false
    record("Поток событий недоступен. Повтор через 15 секунд")
    DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in self?.start(id) }
  }
  func alert(_ title: String, _ date: Date, _ id: UUID) {
    record(title)
    let p = preferences
    Task {
      var text =
        title + "\n" + String(p.name.prefix(60)) + " · "
        + date.formatted(date: .numeric, time: .standard)
      guard generation == id else { return }
      let photo = p.camera ? await Camera().shoot() : nil
      guard generation == id else { return }
      if p.camera && photo == nil { record("Камера недоступна") }
      if p.battery, let level = batteryLevel() { text += "\nБатарея: " + level }
      if p.location, preferences.location,
        let coords = await Position().read(address: p.useAddress == true)
      {
        text += "\n\n" + p.locationLine(coords)
      }
      guard generation == id else { return }
      if p.ip, preferences.ip, let info = await NetworkLocation.lookup(region: p.ipRegion == true) {
        text += "\n\n" + info
      }
      guard generation == id else { return }
      if queue.count >= 16 {
        record("Очередь заполнена, событие пропущено")
        return
      }
      queue.append((text, preferences.camera ? photo : nil))
      pending = queue.count
      if worker == nil { worker = Task { await self.deliver(id) } }
    }
  }
  func deliver(_ id: UUID) async {
    guard let a = account else { return }
    let api = Telegram(token: a.token)
    while generation == id, let (text, photo) = queue.first {
      do {
        try await api.send(a.chat, text, photo)
        guard generation == id else { return }
        queue.removeFirst()
        pending = queue.count
        record("Telegram принял уведомление")
      } catch {
        guard generation == id else { return }
        if photo != nil {
          queue[0].1 = nil
          record("Фото не отправлено. Повторяем текстом")
          continue
        }
        record((error as? Issue ?? .network).rawValue + " Повтор через минуту")
        try? await Task.sleep(nanoseconds: 60_000_000_000)
      }
    }
    if generation == id { worker = nil }
  }
}
