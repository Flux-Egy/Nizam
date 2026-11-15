import CoreLocation
import Flutter
import UIKit

/// Answers the questions Flutter cannot ask iOS by itself, on the same
/// channels as Android's MainActivity:
///
/// * `nizam/system` → `currentLocation`: one coarse reading, for prayer
///   times (asks for "when in use" permission the first time).
/// * `nizam/compass` (event channel): the heading from true north, for the
///   Qibla compass.
/// * `wallpaperAccent` and `updateWidget` have no iOS equivalent and answer
///   nil.
public class NizamIosPlugin: NSObject, FlutterPlugin, CLLocationManagerDelegate,
  FlutterStreamHandler
{
  private let locationManager = CLLocationManager()
  private let headingManager = CLLocationManager()
  private var pendingResults: [FlutterResult] = []
  private var headingSink: FlutterEventSink?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = NizamIosPlugin()
    let system = FlutterMethodChannel(
      name: "nizam/system", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: system)
    let compass = FlutterEventChannel(
      name: "nizam/compass", binaryMessenger: registrar.messenger())
    compass.setStreamHandler(instance)
  }

  override init() {
    super.init()
    locationManager.delegate = self
    locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    headingManager.delegate = self
  }

  /// Authorization status on every iOS version the app supports.
  private func status(_ manager: CLLocationManager) -> CLAuthorizationStatus {
    if #available(iOS 14.0, *) {
      return manager.authorizationStatus
    }
    return CLLocationManager.authorizationStatus()
  }

  // MARK: - Method channel

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "currentLocation":
      requestLocation(result)
    case "wallpaperAccent", "updateWidget":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func requestLocation(_ result: @escaping FlutterResult) {
    guard CLLocationManager.locationServicesEnabled() else {
      result(nil)
      return
    }
    pendingResults.append(result)
    switch status(locationManager) {
    case .notDetermined:
      locationManager.requestWhenInUseAuthorization()
    case .authorizedWhenInUse, .authorizedAlways:
      locationManager.requestLocation()
    default:
      finishLocation(nil)
    }
  }

  private func finishLocation(_ location: CLLocation?) {
    let value: [String: Double]? = location.map {
      ["latitude": $0.coordinate.latitude, "longitude": $0.coordinate.longitude]
    }
    let results = pendingResults
    pendingResults.removeAll()
    for result in results { result(value) }
  }

  // iOS 13.
  public func locationManager(
    _ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus
  ) {
    authorizationChanged(manager)
  }

  // iOS 14 and later.
  public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    authorizationChanged(manager)
  }

  private func authorizationChanged(_ manager: CLLocationManager) {
    guard manager === locationManager, !pendingResults.isEmpty else { return }
    switch status(manager) {
    case .authorizedWhenInUse, .authorizedAlways:
      manager.requestLocation()
    case .notDetermined:
      break
    default:
      finishLocation(nil)
    }
  }

  public func locationManager(
    _ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]
  ) {
    if manager === locationManager { finishLocation(locations.last) }
  }

  public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    if manager === locationManager { finishLocation(manager.location) }
  }

  // MARK: - Compass (event channel)

  public func onListen(
    withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else {
      return FlutterError(code: "no_sensor", message: "This phone has no compass", details: nil)
    }
    headingSink = events
    headingManager.headingFilter = 1
    // True north needs location permission; ask (when in use) if needed.
    if status(headingManager) == .notDetermined {
      headingManager.requestWhenInUseAuthorization()
    }
    headingManager.startUpdatingHeading()
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    headingManager.stopUpdatingHeading()
    headingSink = nil
    return nil
  }

  public func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
    guard let sink = headingSink else { return }
    // trueHeading is negative when it cannot be worked out (no location);
    // fall back to magnetic north then.
    let heading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
    // Map iOS accuracy (degrees of error) onto Android's 0–3 scale.
    let error = newHeading.headingAccuracy
    let accuracy: Int = error < 0 ? 0 : error <= 10 ? 3 : error <= 25 ? 2 : 1
    sink(["heading": heading, "accuracy": accuracy])
  }

  public func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
    true
  }
}
