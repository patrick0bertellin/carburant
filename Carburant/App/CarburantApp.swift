import SwiftUI

@main
struct CarburantApp: App {
    @StateObject private var model = StationsViewModel.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
        }
    }
}
