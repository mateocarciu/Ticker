import SwiftUI

@main
struct TickerApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup("Ticker") {
            SettingsView()
                .environmentObject(appState)
                .frame(minWidth: 560, minHeight: 520)
                .onAppear {
                    appState.start()
                }
        }
    }
}
