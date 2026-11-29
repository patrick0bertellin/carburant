import XCTest
import CoreLocation
@testable import Carburant

final class StationDecoderTests: XCTestCase {
    private let sample = """
    {
      "total_count": 2,
      "results": [
        {
          "id": 78000001,
          "cp": "78000",
          "adresse": "12 avenue de Paris",
          "ville": "Versailles",
          "geom": { "lon": 2.1301, "lat": 48.8014 },
          "horaires_automate_24_24": "Oui",
          "services_service": ["Lavage automatique", "Boutique alimentaire"],
          "gazole_prix": 1.689,
          "gazole_maj": "2026-11-29T08:15:00+00:00",
          "e10_prix": 1.759,
          "e10_maj": "2026-11-29T08:15:00+00:00",
          "sp98_prix": null,
          "carburants_indisponibles": ["E10"]
        },
        {
          "id": "78000002",
          "cp": "78150",
          "adresse": "Route nationale 186",
          "ville": "Le Chesnay",
          "latitude": "4882100",
          "longitude": "212000",
          "gazole_prix": "1.659"
        },
        { "adresse": "sans identifiant ni position" }
      ]
    }
    """.data(using: .utf8)!

    func testDecodesStations() throws {
        let stations = try StationDecoder.decode(sample)
        XCTAssertEqual(stations.count, 2)

        let first = stations[0]
        XCTAssertEqual(first.id, "78000001")
        XCTAssertEqual(first.city, "Versailles")
        XCTAssertEqual(first.latitude, 48.8014, accuracy: 0.0001)
        XCTAssertEqual(first.price(for: .gazole)?.price, 1.689)
        XCTAssertNotNil(first.price(for: .gazole)?.updatedAt)
        XCTAssertNil(first.price(for: .sp98))
        XCTAssertTrue(first.isAvailable(.gazole))
        XCTAssertFalse(first.isAvailable(.e10), "E10 est signalé en rupture")
        XCTAssertTrue(first.isOpen24h)
        XCTAssertEqual(first.services.count, 2)
    }

    func testFallsBackToScaledCoordinatesAndStringValues() throws {
        let second = try StationDecoder.decode(sample)[1]
        XCTAssertEqual(second.latitude, 48.821, accuracy: 0.0001)
        XCTAssertEqual(second.longitude, 2.12, accuracy: 0.0001)
        XCTAssertEqual(second.price(for: .gazole)?.price, 1.659)
    }

    func testRejectsInvalidPayload() {
        XCTAssertThrowsError(try StationDecoder.decode(Data("[]".utf8)))
    }

    func testBuildsGeographicQuery() throws {
        let url = FuelPriceAPI.url(
            around: CLLocationCoordinate2D(latitude: 48.8014, longitude: 2.1301),
            radiusKm: 5,
            fuel: .e85
        )
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let clause = try XCTUnwrap(components.queryItems?.first { $0.name == "where" }?.value)
        XCTAssertEqual(clause, "within_distance(geom, geom'POINT(2.130100 48.801400)', 5.0km) and e85_prix is not null")
        XCTAssertEqual(components.queryItems?.first { $0.name == "limit" }?.value, "100")
    }
}
