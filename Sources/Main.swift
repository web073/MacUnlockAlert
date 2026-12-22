import SwiftUI

@main @MainActor final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
  static func main() {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
  }
  lazy var model = Model()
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
    window.contentView = NSHostingView(rootView: Content(model: model))
    window.center()
    let main = NSMenu()
    let app = main.addItem(withTitle: "Mac Unlock Alert", action: nil, keyEquivalent: "")
    let appMenu = NSMenu()
    appMenu.addItem(
      withTitle: "Завершить", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    app.submenu = appMenu
    let edit = main.addItem(withTitle: "Правка", action: nil, keyEquivalent: "")
    let sub = NSMenu(title: "Правка")
    for (title, action, key) in [
      ("Вырезать", "cut:", "x"), ("Копировать", "copy:", "c"), ("Вставить", "paste:", "v"),
      ("Выбрать всё", "selectAll:", "a"),
    ] {
      sub.addItem(withTitle: title, action: Selector(action), keyEquivalent: key)
    }
    edit.submenu = sub
    NSApp.mainMenu = main
    if model.account == nil
      || NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAEPropData)?
        .enumCodeValue != keyAELaunchedAsLogInItem
    {
      show()
    }
  }
  func menuNeedsUpdate(_ menu: NSMenu) {
    menu.removeAllItems()
    menu.addItem(withTitle: model.status, action: nil, keyEquivalent: "")
    menu.addItem(.separator())
    menu.addItem(withTitle: "Открыть настройки…", action: #selector(show), keyEquivalent: ",")
      .target = self
    if model.account != nil {
      menu.addItem(
        withTitle: model.preferences.enabled ? "Приостановить" : "Возобновить",
        action: #selector(toggle), keyEquivalent: ""
      ).target = self
    }
    menu.addItem(
      withTitle: "Завершить", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
  }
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
