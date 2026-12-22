import Foundation

final class Stream {
  let process = Process()
  func start(onLine: @escaping (String) -> Void, ended: @escaping () -> Void) throws {
    let pipe = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/log")
    process.arguments = [
      "stream", "--style", "syslog", "--predicate",
      #"process == "loginwindow" AND (eventMessage CONTAINS "kScreenIsUnlocked" OR eventMessage CONTAINS "unlockLoginKeychainFromScreenLock" OR eventMessage CONTAINS "INCORRECT password" OR eventMessage CONTAINS "kScreenIsLocked" OR eventMessage CONTAINS "APEventTouchIDMatch" OR eventMessage CONTAINS "APEventContinuityUnlocked")"#,
    ]
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    try process.run()
    DispatchQueue.global(qos: .utility).async {
      var pending = Data()
      while true {
        let chunk = pipe.fileHandleForReading.availableData
        if chunk.isEmpty { break }
        pending.append(chunk)
        while let i = pending.firstIndex(of: 10) {
          let line = String(decoding: pending[..<i], as: UTF8.self)
          pending.removeSubrange(...i)
          DispatchQueue.main.async { onLine(line) }
        }
      }
      DispatchQueue.main.async { ended() }
    }
  }
  func stop() { if process.isRunning { process.terminate() } }
  deinit { stop() }
}
