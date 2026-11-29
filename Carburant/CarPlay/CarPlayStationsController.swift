import CarPlay
import Combine
import MapKit
import UIKit

/// Affiche les stations sur l'écran CarPlay avec le template « point of interest ».
@MainActor
final class CarPlayStationsController: NSObject {
    private let interfaceController: CPInterfaceController
    private let scene: CPTemplateApplicationScene
    private let model: StationsViewModel
    private var cancellables = Set<AnyCancellable>()
    private lazy var template = makeTemplate()

    /// CarPlay limite le nombre de points affichés par le template.
    private let maxPoints = 12

    init(interfaceController: CPInterfaceController, scene: CPTemplateApplicationScene, model: StationsViewModel) {
        self.interfaceController = interfaceController
        self.scene = scene
        self.model = model
        super.init()
    }

    func start() {
        interfaceController.setRootTemplate(template, animated: false, completion: nil)

        model.$results
            .receive(on: RunLoop.main)
            .sink { [weak self] results in self?.update(with: results) }
            .store(in: &cancellables)

        model.$fuel
            .receive(on: RunLoop.main)
            .sink { [weak self] fuel in self?.updateTitle(fuel: fuel) }
            .store(in: &cancellables)

        if model.results.isEmpty {
            Task { await model.useCurrentLocation() }
        }
    }

    // MARK: - Template

    private func makeTemplate() -> CPPointOfInterestTemplate {
        let template = CPPointOfInterestTemplate(title: title(for: model.fuel), pointsOfInterest: [], selectedIndex: NSNotFound)
        template.pointOfInterestDelegate = self

        let fuelButton = CPBarButton(title: "Carburant") { [weak self] _ in
            self?.showFuelPicker()
        }
        let refreshButton = CPBarButton(image: UIImage(systemName: "arrow.clockwise")!) { [weak self] _ in
            guard let self else { return }
            Task { await self.model.useCurrentLocation() }
        }
        template.trailingNavigationBarButtons = [fuelButton]
        template.leadingNavigationBarButtons = [refreshButton]
        return template
    }

    private func title(for fuel: FuelType?) -> String {
        fuel.map { "Stations · \($0.label)" } ?? "Stations"
    }

    private func updateTitle(fuel: FuelType?) {
        template.title = title(for: fuel)
    }

    private func update(with results: [StationsViewModel.Result]) {
        let points = results.prefix(maxPoints).map(makePoint)
        template.setPointsOfInterest(Array(points), selectedIndex: points.isEmpty ? NSNotFound : 0)
    }

    private func makePoint(for result: StationsViewModel.Result) -> CPPointOfInterest {
        let station = result.station
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: station.coordinate))
        mapItem.name = station.displayName

        let priceText: String
        if let fuel = model.fuel, let price = station.price(for: fuel) {
            priceText = station.isAvailable(fuel) ? Format.price(price.price) : "Rupture"
        } else {
            priceText = "\(station.prices.count) carburants"
        }

        let point = CPPointOfInterest(
            location: mapItem,
            title: station.displayName,
            subtitle: "\(priceText) · \(Format.distance(result.distance))",
            summary: station.displayCity,
            detailTitle: station.displayName,
            detailSubtitle: priceText,
            detailSummary: "\(station.displayCity) · \(Format.distance(result.distance))",
            pinImage: UIImage(systemName: "fuelpump.fill")
        )
        point.primaryButton = CPTextButton(title: "Itinéraire", textStyle: .confirm) { [weak self] _ in
            self?.navigate(to: station)
        }
        return point
    }

    private func navigate(to station: Station) {
        let url = NavigationLauncher.directionsURL(to: station, with: .appleMaps)
        scene.open(url, options: nil, completionHandler: nil)
    }

    // MARK: - Choix du carburant

    private func showFuelPicker() {
        let items: [CPListItem] = FuelType.allCases.map { fuel in
            let item = CPListItem(text: fuel.label, detailText: nil)
            if fuel == model.fuel {
                item.setDetailText("Sélectionné")
            }
            item.handler = { [weak self] _, completion in
                guard let self else { completion(); return }
                self.model.fuel = fuel
                Task {
                    await self.model.refresh()
                    completion()
                }
                self.interfaceController.popTemplate(animated: true, completion: nil)
            }
            return item
        }
        let list = CPListTemplate(title: "Carburant", sections: [CPListSection(items: items)])
        interfaceController.pushTemplate(list, animated: true, completion: nil)
    }
}

extension CarPlayStationsController: CPPointOfInterestTemplateDelegate {
    nonisolated func pointOfInterestTemplate(_ pointOfInterestTemplate: CPPointOfInterestTemplate,
                                             didChangeMapRegion region: MKCoordinateRegion) {
        // Étape suivante possible : relancer la recherche quand le conducteur déplace la carte.
    }
}
