import Foundation
import CoreLocation

/// Prix d'un carburant dans une station.
struct FuelPrice: Hashable {
    let fuel: FuelType
    /// Prix en euros par litre.
    let price: Double
    /// Date de dernière mise à jour du prix.
    let updatedAt: Date?
}

/// Une station-service telle que renvoyée par l'API.
struct Station: Identifiable, Hashable {
    let id: String
    let address: String
    let city: String
    let postalCode: String
    let latitude: Double
    let longitude: Double
    let prices: [FuelPrice]
    /// Carburants signalés en rupture.
    let unavailableFuels: Set<FuelType>
    let isOpen24h: Bool
    let services: [String]

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }

    func price(for fuel: FuelType) -> FuelPrice? {
        prices.first { $0.fuel == fuel }
    }

    func isAvailable(_ fuel: FuelType) -> Bool {
        price(for: fuel) != nil && !unavailableFuels.contains(fuel)
    }

    func distance(from origin: CLLocation) -> CLLocationDistance {
        location.distance(from: origin)
    }
}
