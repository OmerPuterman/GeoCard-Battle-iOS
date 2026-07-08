import Foundation
import CoreLocation

protocol LocationManagerDelegate: AnyObject {
    func didUpdateLocationStatus(side: String)
}

class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    weak var delegate: LocationManagerDelegate?
    
    let midLongitude: Double = 34.817549168324334
    
    override init() {
        super.init()
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        let side = location.coordinate.longitude > midLongitude ? "East Side" : "West Side"
        delegate?.didUpdateLocationStatus(side: side)
        
        manager.stopUpdatingLocation()
    }
}
