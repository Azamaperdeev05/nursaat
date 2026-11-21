import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    @Published var authorizationStatus: CLAuthorizationStatus?
    @Published var locationError: Error?
    @Published var isDetecting = false
    
    var onLocationDetected: ((String, String, String) -> Void)?
    var onPermissionDenied: (() -> Void)?
    
    override init() {
        super.init()
        manager.delegate = self
    }
    
    func requestPermissionAndLocation() {
        isDetecting = true
        let status = manager.authorizationStatus
        if status == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if status == .denied || status == .restricted {
            isDetecting = false
            onPermissionDenied?()
        } else {
            manager.startUpdatingLocation()
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        DispatchQueue.main.async {
            self.authorizationStatus = status
        }
        if status == .authorizedAlways {
            manager.startUpdatingLocation()
        } else if status == .denied || status == .restricted {
            isDetecting = false
            onPermissionDenied?()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        manager.stopUpdatingLocation()
        
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                self?.isDetecting = false
                if let placemark = placemarks?.first {
                    let city = placemark.locality ?? placemark.subAdministrativeArea ?? placemark.administrativeArea ?? "Анықталған орын"
                    let lat = String(format: "%.6f", location.coordinate.latitude)
                    let lng = String(format: "%.6f", location.coordinate.longitude)
                    self?.onLocationDetected?(city, lat, lng)
                } else {
                    let lat = String(format: "%.6f", location.coordinate.latitude)
                    let lng = String(format: "%.6f", location.coordinate.longitude)
                    self?.onLocationDetected?("Анықталған орын", lat, lng)
                }
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.isDetecting = false
            self.locationError = error
        }
    }
}
