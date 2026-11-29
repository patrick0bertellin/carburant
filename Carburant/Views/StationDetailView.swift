import SwiftUI
import MapKit

struct StationDetailView: View {
    let result: StationsViewModel.Result

    private var station: Station { result.station }

    var body: some View {
        List {
            Section {
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: station.coordinate,
                    latitudinalMeters: 800,
                    longitudinalMeters: 800
                ))) {
                    Marker(station.displayName, systemImage: "fuelpump.fill", coordinate: station.coordinate)
                }
                .frame(height: 180)
                .listRowInsets(EdgeInsets())

                VStack(alignment: .leading, spacing: 4) {
                    Text(station.displayName).font(.headline)
                    Text(station.displayCity).foregroundStyle(.secondary)
                    Text("À \(Format.distance(result.distance))").font(.subheadline)
                    if station.isOpen24h {
                        Label("Automate 24h/24", systemImage: "clock")
                            .font(.subheadline)
                    }
                }
            }

            Section("Itinéraire") {
                Button {
                    NavigationLauncher.open(station, with: .appleMaps)
                } label: {
                    Label("Y aller avec Plans", systemImage: "map")
                }
                if NavigationLauncher.isWazeInstalled {
                    Button {
                        NavigationLauncher.open(station, with: .waze)
                    } label: {
                        Label("Y aller avec Waze", systemImage: "car")
                    }
                }
            }

            Section("Prix") {
                ForEach(FuelType.allCases) { fuel in
                    HStack {
                        Text(fuel.label)
                        Spacer()
                        if let price = station.price(for: fuel) {
                            if station.unavailableFuels.contains(fuel) {
                                Text("Rupture").foregroundStyle(.red)
                            } else {
                                VStack(alignment: .trailing) {
                                    Text(Format.price(price.price)).monospacedDigit()
                                    if let date = price.updatedAt {
                                        Text(Format.relative(date))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        } else {
                            Text("Non distribué").foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !station.services.isEmpty {
                Section("Services") {
                    ForEach(station.services, id: \.self) { Text($0) }
                }
            }
        }
        .navigationTitle(station.city.capitalized)
        .navigationBarTitleDisplayMode(.inline)
    }
}
