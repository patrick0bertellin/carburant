import SwiftUI

struct FiltersView: View {
    @EnvironmentObject private var model: StationsViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Picker("Carburant", selection: $model.fuel) {
                    Text("Tous").tag(FuelType?.none)
                    ForEach(FuelType.allCases) { fuel in
                        Text(fuel.label).tag(FuelType?.some(fuel))
                    }
                }
                Picker("Rayon", selection: $model.radiusKm) {
                    ForEach(StationsViewModel.radiusOptions, id: \.self) { km in
                        Text("\(Int(km)) km").tag(km)
                    }
                }
                Picker("Trier par", selection: $model.sortOrder) {
                    ForEach(StationsViewModel.SortOrder.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                Toggle("Masquer les ruptures", isOn: $model.onlyAvailable)
                    .disabled(model.fuel == nil)
            }
            .navigationTitle("Filtres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") {
                        dismiss()
                        Task { await model.refresh() }
                    }
                }
            }
        }
    }
}
