import Foundation
import CoreLocation

public final class CoreMotionHeadingProvider: NSObject, HeadingProviding, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var latest: Double = 0
    public override init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = 5
        manager.requestWhenInUseAuthorization()
        if CLLocationManager.headingAvailable() { manager.startUpdatingHeading() }
    }
    public func currentHeadingDegrees() -> Double? { latest }
    public func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        latest = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
    }
}