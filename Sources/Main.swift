import Combine
import SwiftUI

@main @MainActor final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
  static func main() {
    Language.english = Language.initial(defaults: .standard, preferred: Locale.preferredLanguages)
    UserDefaults.standard.set(Language.english, forKey: Language.key)
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
  }
  lazy var model = Model()
  let updates = Updates()
  var badge: AnyCancellable?
  var window: NSWindow!
  var item: NSStatusItem!
  func applicationDidFinishLaunching(_ notification: Notification) {
    Installation.offer(automatic: true) { self.startInterface() }
  }
  func startInterface() {
    _ = Dock.apply(UserDefaults.standard.bool(forKey: Dock.key))
    item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let shield = NSImage(
      systemSymbolName: "lock.shield", accessibilityDescription: "Mac Unlock Alert")
    let size = NSImage.SymbolConfiguration(pointSize: 17, weight: .medium, scale: .medium)
    item.button?.image = shield?.withSymbolConfiguration(size) ?? shield
    item.button?.toolTip = "Mac Unlock Alert"
    let menu = NSMenu()
    menu.delegate = self
    item.menu = menu
    window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 782, height: 562),
      styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
    window.title = "Mac Unlock Alert"
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: Content(model: model, updates: updates))
    badge = updates.$available.sink { [weak self] version in
      guard let item = self?.item else { return }
      item.length = version == nil ? NSStatusItem.squareLength : NSStatusItem.variableLength
      item.button?.imagePosition = version == nil ? .imageOnly : .imageLeading
      item.button?.title = version == nil ? "" : "↑"
      item.button?.toolTip =
        version.map { L("Доступна версия ", "Version available: ") + $0 } ?? "Mac Unlock Alert"
    }
    updates.checkIfDue()
    Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
      Task { @MainActor in self?.updates.checkIfDue() }
    }
    window.center()
    configureMenu()
    model.languageChanged = { [weak self] in self?.configureMenu() }
    if model.account == nil
      || NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAEPropData)?
        .enumCodeValue != keyAELaunchedAsLogInItem
    {
      show()
    }
  }
  func configureMenu() {
    item.button?.toolTip =
      updates.available.map { L("Доступна версия ", "Version available: ") + $0 }
      ?? "Mac Unlock Alert"
    let main = NSMenu()
    let app = main.addItem(withTitle: "Mac Unlock Alert", action: nil, keyEquivalent: "")
    let appMenu = NSMenu()
    appMenu.addItem(
      withTitle: L("Завершить", "Quit"), action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q")
    app.submenu = appMenu
    let edit = main.addItem(withTitle: L("Правка", "Edit"), action: nil, keyEquivalent: "")
    let sub = NSMenu(title: L("Правка", "Edit"))
    for (title, action, key) in [
      (L("Вырезать", "Cut"), "cut:", "x"), (L("Копировать", "Copy"), "copy:", "c"),
      (L("Вставить", "Paste"), "paste:", "v"),
      (L("Выбрать всё", "Select All"), "selectAll:", "a"),
    ] {
      sub.addItem(withTitle: title, action: Selector(action), keyEquivalent: key)
    }
    edit.submenu = sub
    NSApp.mainMenu = main
  }
  func menuNeedsUpdate(_ menu: NSMenu) {
    menu.removeAllItems()
    menu.addItem(withTitle: model.status, action: nil, keyEquivalent: "")
    menu.addItem(.separator())
    if let version = updates.available {
      menu.addItem(
        withTitle: L("Скачать ", "Download ") + version + L(" с GitHub…", " from GitHub…"),
        action: #selector(openRelease), keyEquivalent: ""
      ).target = self
    }
    menu.addItem(
      withTitle: L("Открыть настройки…", "Open Settings…"), action: #selector(show),
      keyEquivalent: ","
    )
    .target = self
    if model.account != nil {
      menu.addItem(
        withTitle: model.preferences.enabled
          ? L("Приостановить", "Pause") : L("Возобновить", "Resume"),
        action: #selector(toggle), keyEquivalent: ""
      ).target = self
    }
    menu.addItem(
      withTitle: L("Завершить", "Quit"), action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q")
  }
  @objc func openRelease() { NSWorkspace.shared.open(Release.page) }
  @objc func show() {
    guard window != nil else { return }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
  }
  @objc func toggle() { model.preferences.enabled.toggle() }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    show()
    return true
  }
  func applicationWillTerminate(_ notification: Notification) {
    if window != nil { model.stream?.stop() }
  }
}
