import SwiftUI
import AppKit

@main
struct CasioCalculatorApp: App {
    @StateObject private var calculator = CalculatorEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(calculator)
                .onAppear {
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps: true)
                }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 780, height: 480)
        .windowResizability(.contentMinSize)
    }
}
