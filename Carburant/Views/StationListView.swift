import SwiftUI

struct StationListView: View {
    @EnvironmentObject private var model: StationsViewModel

    var body: some View {
        List {
            Section {
                ForEach(model.results) { result in
                    NavigationLink(value: result) {
                        StationRow(result: result, fuel: model.fuel)
                    }
                }
            } footer: {
                if let date = model.lastRefresh {
                    Text("Mis à jour \(Format.relative(date)) · Source : prix-carburants.gouv.fr")
                }
            }
        }
        .listStyle(.plain)
    }
}

struct StationRow: View {
    let result: StationsViewModel.Result
    let fuel: FuelType?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(result.station.displayName)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(result.station.displayCity) · \(Format.distance(result.distance))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            trailing
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private var trailing: some View {
        if let fuel {
            if let price = result.station.price(for: fuel), result.station.isAvailable(fuel) {
                Text(Format.price(price.price))
                    .font(.title3.monospacedDigit().weight(.semibold))
            } else {
                Text("Rupture")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.red)
            }
        } else {
            Text("\(result.station.prices.count) carburants")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
