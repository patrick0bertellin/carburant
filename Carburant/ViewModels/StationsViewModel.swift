import Foundation
import CoreLocation
import Combine

/// État partagé entre l'écran iPhone et l'écran CarPlay.
@MainActor
final class StationsViewModel: ObservableObject {
    static let shared = StationsViewModel()

    enum SearchOrigin: Equatable {
        case currentLocation
        case place(PlaceSearch.Place)

        var label: String {
            switch self {
            case .currentLocation: return "Ma position"
            case .place(let place): return place.name
            }
        }
    }

    enum SortOrder: String, CaseIterable, Identifiable {
        case price, distance
        var id: String { rawValue }
        var label: String { self == .price ? "Prix" : "Distance" }
    }

    struct Result: Identifiable, Hashable {
        let station: Station
        let distance: CLLocationDistance
        var id: String { station.id }
    }

    // Critères de recherche
    @Published var fuel: FuelType? = .gazole
    @Published var radiusKm: Double = 5
    @Published var sortOrder: SortOrder = .price
    @Published var onlyAvailable = true
    @Published private(set) var origin: SearchOrigin = .currentLocation

    // Résultats
    @Published private(set) var results: [Result] = []
    @Published private(set) var center: CLLocationCoordinate2D?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var lastRefresh: Date?

    static let radiusOptions: [Double] = [2, 5, 10, 20, 30]

    let locationService: LocationService
    private let api: FuelPriceProviding
    private var rawStations: [Station] = []
    private var cancellables = Set<AnyCancellable>()

    init(api: FuelPriceProviding = FuelPriceAPI(), locationService: LocationService? = nil) {
        self.api = api
        self.locationService = locationService ?? LocationService()

        // Le tri et le filtre de disponibilité se recalculent sans nouvel appel réseau.
        Publishers.CombineLatest($sortOrder, $onlyAvailable)
            .dropFirst()
            .sink { [weak self] _, _ in
                Task { @MainActor in self?.applyFilters() }
            }
            .store(in: &cancellables)
    }

    /// Recherche autour de la position actuelle.
    func useCurrentLocation() async {
        origin = .currentLocation
        await refresh()
    }

    /// Recherche autour d'une localité saisie.
    func search(place query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        do {
            origin = .place(try await PlaceSearch.find(trimmed))
            await refresh()
        } catch {
            isLoading = false
            errorMessage = "Localité introuvable : \(trimmed)"
        }
    }

    /// Recharge les stations avec les critères actuels.
    func refresh() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let coordinate: CLLocationCoordinate2D
            switch origin {
            case .currentLocation:
                coordinate = try await locationService.currentLocation().coordinate
            case .place(let place):
                coordinate = place.coordinate
            }
            center = coordinate
            rawStations = try await api.stations(around: coordinate, radiusKm: radiusKm, fuel: fuel)
            lastRefresh = Date()
            applyFilters()
        } catch is CancellationError {
            // Une nouvelle recherche a remplacé celle-ci.
        } catch let error as CLError where error.code == .denied {
            errorMessage = "Autorise l'accès à ta position dans Réglages, ou recherche une localité."
        } catch {
            errorMessage = "Impossible de charger les prix. Vérifie ta connexion."
        }
    }

    func applyFilters() {
        guard let center else { results = []; return }
        let origin = CLLocation(latitude: center.latitude, longitude: center.longitude)

        var list = rawStations.map { Result(station: $0, distance: $0.distance(from: origin)) }
        if onlyAvailable, let fuel {
            list = list.filter { $0.station.isAvailable(fuel) }
        }
        list.sort { lhs, rhs in
            switch sortOrder {
            case .distance:
                return lhs.distance < rhs.distance
            case .price:
                let lp = fuel.flatMap { lhs.station.price(for: $0)?.price } ?? .infinity
                let rp = fuel.flatMap { rhs.station.price(for: $0)?.price } ?? .infinity
                return lp == rp ? lhs.distance < rhs.distance : lp < rp
            }
        }
        results = list
    }
}
