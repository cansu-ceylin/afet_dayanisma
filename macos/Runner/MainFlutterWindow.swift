import Cocoa
import CoreLocation
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  // Mac'e özel konum servisi (aşağıda). Pencere yaşadığı sürece tutulur.
  private let macLocation = MacLocation()

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Telefon ekranı oranında pencere (sunumda telefon gibi görünsün).
    let size = NSSize(width: 420, height: 860)
    self.setContentSize(size)
    self.contentMinSize = NSSize(width: 360, height: 640)
    self.title = "Afet Dayanışma"
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Dart tarafı "afet/location" kanalından konum ister.
    let channel = FlutterMethodChannel(
      name: "afet/location",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "getLocation", let self = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.macLocation.get(result)
    }

    super.awakeFromNib()
  }
}

/// macOS'un güncel konum API'si ile tek seferlik konum alır.
/// (geolocator eklentisi yeni macOS sürümlerinde izni yanlış okuyor.)
class MacLocation: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var pending: [FlutterResult] = []

  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
  }

  func get(_ result: @escaping FlutterResult) {
    pending.append(result)
    handle(manager.authorizationStatus)
  }

  private func handle(_ status: CLAuthorizationStatus) {
    guard !pending.isEmpty else { return }
    switch status {
    case .notDetermined:
      manager.requestAlwaysAuthorization()  // cevap delegate'e gelir
    case .denied, .restricted:
      finish(error: "PERMISSION_DENIED")
    default:
      manager.requestLocation()
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    handle(manager.authorizationStatus)
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let loc = locations.last else { return }
    let callbacks = pending
    pending = []
    callbacks.forEach {
      $0(["lat": loc.coordinate.latitude, "lng": loc.coordinate.longitude])
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    finish(error: error.localizedDescription)
  }

  private func finish(error: String) {
    let callbacks = pending
    pending = []
    callbacks.forEach { $0(FlutterError(code: "LOCATION", message: error, details: nil)) }
  }
}
