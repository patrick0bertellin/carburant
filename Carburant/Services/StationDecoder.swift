import Foundation

/// Transforme la réponse JSON de l'API Explore v2.1 en `Station`.
///
/// Le décodage est volontairement tolérant : un champ absent ou mal formé
/// ne fait pas échouer toute la liste, la station concernée est simplement ignorée
/// si ses informations essentielles (identifiant, position) manquent.
enum StationDecoder {
    enum DecodingError: Error {
        case invalidPayload
    }

    static func decode(_ data: Data) throws -> [Station] {
        guard
            let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let results = root["results"] as? [[String: Any]]
        else {
            throw DecodingError.invalidPayload
        }
        return results.compactMap(station(from:))
    }

    static func station(from record: [String: Any]) -> Station? {
        guard let id = string(record["id"]) else { return nil }
        guard let (lat, lon) = coordinates(from: record) else { return nil }

        let prices: [FuelPrice] = FuelType.allCases.compactMap { fuel in
            guard let price = double(record["\(fuel.fieldPrefix)_prix"]), price > 0 else { return nil }
            let updated = date(record["\(fuel.fieldPrefix)_maj"])
            return FuelPrice(fuel: fuel, price: price, updatedAt: updated)
        }

        let unavailable = Set(stringArray(record["carburants_indisponibles"]).compactMap(FuelType.init(apiName:)))

        return Station(
            id: id,
            address: string(record["adresse"]) ?? "",
            city: string(record["ville"]) ?? "",
            postalCode: string(record["cp"]) ?? "",
            latitude: lat,
            longitude: lon,
            prices: prices,
            unavailableFuels: unavailable,
            isOpen24h: (string(record["horaires_automate_24_24"]) ?? "").lowercased() == "oui",
            services: stringArray(record["services_service"])
        )
    }

    // MARK: - Helpers

    private static func coordinates(from record: [String: Any]) -> (Double, Double)? {
        if let geom = record["geom"] as? [String: Any],
           let lat = double(geom["lat"]), let lon = double(geom["lon"]) {
            return (lat, lon)
        }
        // Repli : les champs bruts sont exprimés en degrés × 100 000.
        if var lat = double(record["latitude"]), var lon = double(record["longitude"]) {
            if abs(lat) > 90 { lat /= 100_000 }
            if abs(lon) > 180 { lon /= 100_000 }
            return (lat, lon)
        }
        return nil
    }

    private static func string(_ value: Any?) -> String? {
        switch value {
        case let s as String: return s.isEmpty ? nil : s
        case let n as NSNumber: return n.stringValue
        default: return nil
        }
    }

    private static func double(_ value: Any?) -> Double? {
        switch value {
        case let n as NSNumber: return n.doubleValue
        case let s as String: return Double(s.replacingOccurrences(of: ",", with: "."))
        default: return nil
        }
    }

    private static func stringArray(_ value: Any?) -> [String] {
        switch value {
        case let array as [String]: return array
        case let s as String:
            // Certains exports renvoient une liste séparée par des « ; ».
            return s.split(separator: ";").map { $0.trimmingCharacters(in: .whitespaces) }
        default: return []
        }
    }

    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    private static func date(_ value: Any?) -> Date? {
        guard let s = value as? String else { return nil }
        return isoFormatter.date(from: s)
    }
}
