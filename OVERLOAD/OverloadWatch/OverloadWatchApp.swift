import SwiftUI

@main
struct OverloadWatchApp: App {
    @StateObject private var model = WatchSessionModel()
    @StateObject private var heart = WatchHeartRateMonitor()

    var body: some Scene {
        WindowGroup {
            WatchRootView()
                .environmentObject(model)
                .environmentObject(heart)
        }
    }
}
