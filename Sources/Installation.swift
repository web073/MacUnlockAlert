import AppKit

enum InstallPaths {
  static let system = URL(fileURLWithPath: "/Applications", isDirectory: true)
  static let personal = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Applications", isDirectory: true)

  static func isInstalled(_ url: URL) -> Bool {
    let path = url.resolvingSymlinksInPath().standardizedFileURL.path
    return [system, personal].contains { path.hasPrefix($0.resolvingSymlinksInPath().path + "/") }
  }

  static func copy(_ source: URL, into directory: URL) throws -> URL {
    let target = directory.appendingPathComponent("Mac Unlock Alert.app", isDirectory: true)
    // copyItem refuses to overwrite an existing installation.
    try FileManager.default.copyItem(at: source, to: target)
    return target
  }
}

@MainActor enum Installation {
  static let skipKey = "declinedInstallation"
  static var installed: Bool { InstallPaths.isInstalled(Bundle.main.bundleURL) }

  static func offer(automatic: Bool, continueHere: @escaping () -> Void) {
    if installed || (automatic && UserDefaults.standard.bool(forKey: skipKey)) {
      continueHere()
      return
    }
    let alert = NSAlert()
    alert.messageText = L(
      "Скопировать Mac Unlock Alert в «Программы»?", "Copy Mac Unlock Alert to Applications?")
    alert.informativeText =
      L(
        "Приложение откроется из папки «Программы». После этого можно извлечь образ диска или удалить загруженную копию.",
        "The app will reopen from Applications. You can then eject the disk image or delete the downloaded copy."
      )
    alert.addButton(withTitle: L("Скопировать в «Программы»", "Copy to Applications"))
    alert.addButton(withTitle: L("Оставить здесь", "Keep here"))
    NSApp.activate(ignoringOtherApps: true)
    guard alert.runModal() == .alertFirstButtonReturn else {
      UserDefaults.standard.set(true, forKey: skipKey)
      continueHere()
      return
    }
    do {
      let target = try InstallPaths.copy(Bundle.main.bundleURL, into: InstallPaths.system)
      let config = NSWorkspace.OpenConfiguration()
      config.createsNewApplicationInstance = true
      NSWorkspace.shared.openApplication(at: target, configuration: config) { app, error in
        Task { @MainActor in
          if app != nil && error == nil {
            NSApp.terminate(nil)
          } else {
            explain(
              L(
                "Копия сохранена. Откройте её вручную из папки «Программы».",
                "The app was copied. Open it manually from Applications."))
            continueHere()
          }
        }
      }
    } catch {
      let occupied = FileManager.default.fileExists(atPath: "/Applications/Mac Unlock Alert.app")
      explain(
        occupied
          ? L(
            "В «Программах» уже есть Mac Unlock Alert. Существующая копия сохранена. Для обновления завершите приложение и замените его в Finder.",
            "Mac Unlock Alert is already in Applications. Your existing copy is unchanged. To update, quit the app and replace it in Finder."
          )
          : L(
            "Не удалось скопировать приложение. Перетащите его в «Программы» через Finder. Возможно, потребуется пароль администратора.",
            "Could not copy the app. Drag it to Applications in Finder. You may need an administrator password."
          )
      )
      continueHere()
    }
  }

  static func explain(_ message: String) {
    let alert = NSAlert()
    alert.messageText = message
    alert.addButton(withTitle: L("Продолжить здесь", "Continue here"))
    alert.runModal()
  }
}

@MainActor enum Dock {
  static let key = "showDockIcon"
  static func apply(_ visible: Bool) -> Bool {
    let policy: NSApplication.ActivationPolicy = visible ? .regular : .accessory
    return NSApp.activationPolicy() == policy || NSApp.setActivationPolicy(policy)
  }
}
