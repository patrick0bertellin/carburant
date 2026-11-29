import SwiftUI
import MapKit

struct StationMapView: View {
    @EnvironmentObject private var model: StationsViewModel
    @State private var selection: String?

    var body: some View {
        Map(selection: $selection) {
            UserAnnotation()
            ForEach(model.results) { result in
                Marker(markerTitle(for: result), systemImage: "fuelpump.fill", coordinate: result.station.coordinate)
                    .tint(markerTint(for: result))
                    .tag(result.id)
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .safeAreaInset(edge: .bottom) {
            if let id = selection, let result = model.results.first(where: { $0.id == id }) {
                NavigationLink(value: result) {
                    StationRow(result: result, fuel: model.fuel)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .padding()
            }
        }
    }

    private func markerTitle(for result: StationsViewModel.Result) -> String {
        guard let fuel = model.fuel, let price = result.station.price(for: fuel) else {
            return result.station.displayName
        }
        return Format.price(price.price)
    }

    private func markerTint(for result: StationsViewModel.Result) -> Color {
        guard let fuel = model.fuel else { return .blue }
        if !result.station.isAvailable(fuel) { return .gray }
        // La station la moins chère de la liste est mise en avant.
        let cheapest = model.results.compactMap { $0.station.price(for: fuel)?.price }.min()
        return result.station.price(for: fuel)?.price == cheapest ? .green : .orange
    }
}
