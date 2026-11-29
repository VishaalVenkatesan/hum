import SwiftUI

struct DeckApp: App {
    @State private var app = AppController()

    var body: some Scene {
        MenuBarExtra {
            MenuContentView()
                .environment(app)
                .environment(app.store)
                .environment(app.artwork)
                .environment(app.sleepTimer)
                .environment(app.lyrics)
                .environment(app.claudeAlerts)
                .environment(app.keepAwake)
                .environment(app.ports)
                .environment(app.system)
                .environment(app.stats)
                .environment(app.network)
                .environment(app.clipboard)
                .environment(app.timer)
                .environment(app.windows)
                .environment(app.agenda)
                .environment(app.audio)
                .environment(app.storage)
                .environment(app.usage)
        } label: {
            MenuBarLabel()
                .environment(app)
                .environment(app.store)
        }
        .menuBarExtraStyle(.window)
    }
}
