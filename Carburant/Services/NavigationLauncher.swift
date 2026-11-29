import Foundation
import MapKit
import UIKit

/// Ouvre un itinéraire vers une station dans Plans ou Waze.
enum NavigationApp: String, CaseIterable, Identifiable {
    case appleMaps
    case waze

    var id: String { rawValue }

    var label: String {
        switch self {
        case .appleMaps: return "Plans"
        case .waze: return "Waze"
        }
    }
}

enum NavigationLauncher {
    /// URL d'itinéraire, utilisable aussi depuis CarPlay (`CPTemplateApplicationScene.open`).
    static func directionsURL(to station: Station, with app: NavigationApp) -> URL {
        let lat = station.latitude
        let lon = station.longitude
        switch app {
        case .appleMaps:
            return URL(string: "maps://?daddr=\(lat),\(lon)&dirflg=d")!
        case .waze:
            return URL(string: "waze://?ll=\(lat),\(lon)&navigate=yes")!
        }
    }

    static var isWazeInstalled: Bool {
        UIApplication.shared.canOpenURL(URL(string: "waze://")!)
    }

    @MainActor
    static func open(_ station: Station, with app: NavigationApp) {
        switch app {
        case .appleMaps:
            let item = MKMapItem(placemark: MKPlacemark(coordinate: station.coordinate))
            item.name = station.displayName
            item.openInMaps(launchOptions: [
                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving,
            ])
        case .waze:
            UIApplication.shared.open(directionsURL(to: station, with: .waze))
        }
    }
}

extension Station {
    /// Le flux officiel ne fournit pas l'enseigne : on affiche l'adresse.
    var displayName: String {
        address.isEmpty ? city.capitalized : address.capitalized
    }

    var displayCity: String {
        [postalCode, city.capitalized].filter { !$0.isEmpty }.joined(separator: " ")
    }
}
