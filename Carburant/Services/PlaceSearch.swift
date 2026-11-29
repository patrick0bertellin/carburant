import Foundation
import CoreLocation

/// Recherche d'une localité saisie par l'utilisateur (ex. « Lyon », « 78000 »).
enum PlaceSearch {
    struct Place: Hashable {
        let name: String
        let coordinate: CLLocationCoordinate2D

        static func == (lhs: Place, rhs: Place) -> Bool {
            lhs.name == rhs.name
                && lhs.coordinate.latitude == rhs.coordinate.latitude
                && lhs.coordinate.longitude == rhs.coordinate.longitude
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(name)
            hasher.combine(coordinate.latitude)
            hasher.combine(coordinate.longitude)
        }
    }

    enum SearchError: LocalizedError {
        case notFound
        var errorDescription: String? { "Localité introuvable." }
    }

    static func find(_ query: String) async throws -> Place {
        let placemarks = try await CLGeocoder().geocodeAddressString(
            query + ", France",
            in: nil,
            preferredLocale: Locale(identifier: "fr_FR")
        )
        guard let placemark = placemarks.first, let location = placemark.location else {
            throw SearchError.notFound
        }
        let name = [placemark.locality, placemark.postalCode]
            .compactMap { $0 }
            .joined(separator: " ")
        return Place(name: name.isEmpty ? query : name, coordinate: location.coordinate)
    }
}
