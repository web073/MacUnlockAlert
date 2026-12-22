import AppKit

@main @MainActor struct InstallChecks {
  static func main() throws {
    let source = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    let target = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
    precondition(!InstallPaths.isInstalled(source))
    precondition(!InstallPaths.isInstalled(URL(fileURLWithPath: "/Applications-Test/Example.app")))
    precondition(
      InstallPaths.isInstalled(InstallPaths.system.appendingPathComponent("Example.app")))
    precondition(
      InstallPaths.isInstalled(InstallPaths.personal.appendingPathComponent("Example.app")))
    let copy = try InstallPaths.copy(source, into: target)
    precondition(Bundle(url: copy)?.bundleIdentifier == "app.macunlockalert.desktop")
    do {
      _ = try InstallPaths.copy(source, into: target)
      fatalError("Existing copy replaced")
    } catch CocoaError.fileWriteFileExists {}
    print("PASS: paths, copy and conflict")
    _ = NSApplication.shared
    for visible in [false, true, false] {
      precondition(Dock.apply(visible))
      precondition(NSApp.activationPolicy() == (visible ? .regular : .accessory))
    }
    print("PASS: Dock policy on and off")
  }
}
