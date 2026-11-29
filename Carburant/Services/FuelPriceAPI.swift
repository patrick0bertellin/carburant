import Foundation
import CoreLocation

/// Client de l'API ouverte « Prix des carburants en France – flux instantané v2 »
/// publiée sur data.economie.gouv.fr (mise à jour toutes les 10 minutes environ).
protocol FuelPriceProviding {
    func stations(around center: CLLocationCoordinate2D,
                  radiusKm: Double,
                  fuel: FuelType?) async throws -> [Station]
}

struct FuelPriceAPI: FuelPriceProviding {
    static let baseURL = URL(string: "https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/prix-des-carburants-en-france-flux-instantane-v2/records")!

    /// Limite imposée par l'API par requête.
    static let maxResults = 100

    var session: URLSession = .shared

    func stations(around center: CLLocationCoordinate2D,
                  radiusKm: Double,
                  fuel: FuelType?) async throws -> [Station] {
        let request = URLRequest(url: Self.url(around: center, radiusKm: radiusKm, fuel: fuel),
                                 timeoutInterval: 15)
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return try StationDecoder.decode(data)
    }

    /// Construit l'URL de recherche géographique (clause ODSQL `within_distance`).
    static func url(around center: CLLocationCoordinate2D, radiusKm: Double, fuel: FuelType?) -> URL {
        let lon = String(format: "%.6f", locale: Locale(identifier: "en_US_POSIX"), center.longitude)
        let lat = String(format: "%.6f", locale: Locale(identifier: "en_US_POSIX"), center.latitude)
        let radius = String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), radiusKm)
        var clause = "within_distance(geom, geom'POINT(\(lon) \(lat))', \(radius)km)"
        if let fuel {
            clause += " and \(fuel.fieldPrefix)_prix is not null"
        }

        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "where", value: clause),
            URLQueryItem(name: "limit", value: String(maxResults)),
        ]
        return components.url!
    }
}
