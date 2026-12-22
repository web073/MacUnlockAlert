import AVFoundation
import CoreLocation
import Darwin
import Foundation

final class Camera: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
  private let queue = DispatchQueue(label: "app.macunlockalert.camera")
  private let session = AVCaptureSession()
  private var completion: CheckedContinuation<Data?, Never>?
  private var retried = false
  private var first: Data?
  private var firstLight: Double?
  private func capture(_ output: AVCapturePhotoOutput) {
    guard completion != nil, session.isRunning else {
      finish(nil)
      return
    }
    output.capturePhoto(
      with: AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg]), delegate: self
    )
  }
  private func finish(_ data: Data?) {
    guard let c = completion else { return }
    completion = nil
    session.stopRunning()
    c.resume(returning: data ?? first)
    first = nil
  }
  func photoOutput(
    _ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?
  ) {
    let data = error == nil ? photo.fileDataRepresentation() : nil
    queue.async { [self] in
      guard completion != nil else { return }
      let light = CapturePolicy.brightness(data)
      if !retried && CapturePolicy.needsRetry(light) {
        retried = true
        first = data
        firstLight = light
        queue.asyncAfter(deadline: .now() + CapturePolicy.retryDelay) { self.capture(output) }
      } else {
        finish((firstLight ?? -1) > (light ?? -1) ? first : data)
      }
    }
  }
  func shoot() async -> Data? {
    guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { return nil }
    return await withCheckedContinuation { c in
      queue.async { [self] in
        completion = c
        let output = AVCapturePhotoOutput()
        guard let device = AVCaptureDevice.default(for: .video),
          let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input)
        else {
          finish(nil)
          return
        }
        session.addInput(input)
        guard session.canAddOutput(output) else {
          finish(nil)
          return
        }
        session.addOutput(output)
        session.startRunning()
        guard output.availablePhotoCodecTypes.contains(.jpeg) else {
          finish(nil)
          return
        }
        queue.asyncAfter(deadline: .now() + CapturePolicy.warmUp) { self.capture(output) }
        queue.asyncAfter(deadline: .now() + 7) { self.finish(nil) }
      }
    }
  }
}

final class Position: NSObject, CLLocationManagerDelegate {
  let manager = CLLocationManager()
  private var geocoder: CLGeocoder?
  private var wantsAddress = false
  private var fallback: String?
  private var request = UUID()
  var completion: CheckedContinuation<String?, Never>?
  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
  }
  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let p = locations.last, p.horizontalAccuracy >= 0,
      abs(p.timestamp.timeIntervalSinceNow) < 120
    else {
      finish(nil)
      return
    }
    guard completion != nil, geocoder == nil else { return }
    let coords = String(
      format: "%.5f, %.5f", locale: Locale(identifier: "en_US_POSIX"),
      p.coordinate.latitude, p.coordinate.longitude)
    guard wantsAddress else {
      finish(coords)
      return
    }
    fallback = coords
    let current = request
    let service = CLGeocoder()
    geocoder = service
    service.reverseGeocodeLocation(p, preferredLocale: Locale(identifier: L("ru_RU", "en_US"))) {
      [weak self] places, _ in
      guard let self, self.request == current else { return }
      let place = places?.first
      self.finish(
        CapturePolicy.address(
          [
            place?.thoroughfare, place?.subThoroughfare, place?.locality,
            place?.administrativeArea, place?.country, place?.postalCode,
          ], fallback: coords))
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
      if self?.request == current { self?.finish(coords) }
    }
  }
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { finish(nil) }
  func finish(_ value: String?) {
    guard let pending = completion else { return }
    request = UUID()
    completion = nil
    geocoder?.cancelGeocode()
    geocoder = nil
    pending.resume(returning: value ?? fallback)
    fallback = nil
  }
  @MainActor func read(address: Bool = false) async -> String? {
    guard completion == nil else { return nil }
    wantsAddress = address
    let current = request
    return await withCheckedContinuation { c in
      completion = c
      manager.requestLocation()
      DispatchQueue.main.asyncAfter(deadline: .now() + 9) {
        if self.request == current { self.finish(nil) }
      }
    }
  }
}

func batteryLevel() -> String? {
  let p = Process()
  let pipe = Pipe()
  p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
  p.arguments = ["-g", "batt"]
  p.standardOutput = pipe
  guard (try? p.run()) != nil else { return nil }
  let text = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
  return text.range(of: "[0-9]+%", options: .regularExpression).map { String(text[$0]) }
}
