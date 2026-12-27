import SwiftUI

@main
struct GillendeKeukenmeidenApp: App {
    @StateObject private var runner = ShowRunner()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(runner)
                .statusBarHidden().persistentSystemOverlays(.hidden).preferredColorScheme(.dark)
                .onChange(of: phase, initial: true) { _, p in p == .active ? runner.run() : runner.halt() }
        }
    }
}
