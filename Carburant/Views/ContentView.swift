import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: StationsViewModel
    @State private var query = ""
    @State private var showFilters = false
    @State private var display: Display = .list

    enum Display: String, CaseIterable, Identifiable {
        case list = "Liste", map = "Carte"
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                content
            }
            .navigationTitle("Carburant")
            .navigationDestination(for: StationsViewModel.Result.self) { result in
                StationDetailView(result: result)
            }
            .searchable(text: $query, prompt: "Ville ou code postal")
            .onSubmit(of: .search) {
                Task { await model.search(place: query) }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        query = ""
                        Task { await model.useCurrentLocation() }
                    } label: {
                        Label("Ma position", systemImage: "location.fill")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showFilters = true } label: {
                        Label("Filtres", systemImage: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showFilters) {
                FiltersView()
                    .presentationDetents([.medium])
            }
            .refreshable { await model.refresh() }
            .task { await model.refresh() }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            HStack {
                Label(model.origin.label, systemImage: model.origin == .currentLocation ? "location" : "mappin")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(model.fuel?.label ?? "Tous") · \(Int(model.radiusKm)) km")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Picker("Affichage", selection: $display) {
                ForEach(Display.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var content: some View {
        if let error = model.errorMessage {
            ContentUnavailableView {
                Label("Oups", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error)
            } actions: {
                Button("Réessayer") { Task { await model.refresh() } }
            }
        } else if model.isLoading && model.results.isEmpty {
            ProgressView("Recherche des stations…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if model.results.isEmpty {
            ContentUnavailableView("Aucune station",
                                   systemImage: "fuelpump.slash",
                                   description: Text("Élargis le rayon ou change de carburant."))
        } else {
            switch display {
            case .list: StationListView()
            case .map: StationMapView()
            }
        }
    }
}
