import SwiftUI

@main
struct WatchDevApp: App {
    @State private var probe = WatchSessionProbe()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            WatchDevTabs(probe: probe)
                .task { probe.refresh() }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { probe.refresh() }
                }
        }
    }
}

struct WatchDevTabs: View {
    let probe: WatchSessionProbe
    @State private var selection = Tab.home
    @State private var importRequested = false
    @State private var archive = ArchiveLibrary()

    enum Tab: Hashable { case home, apps, watch, diagnostics, settings }

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                DashboardView(probe: probe, importAction: {
                    selection = .apps
                    importRequested = true
                })
            }
            .tabItem { Label("Accueil", systemImage: "house") }
            .tag(Tab.home)

            NavigationStack {
                ArchiveLibraryView(library: archive, importRequested: $importRequested)
            }
            .tabItem { Label("Applications", systemImage: "square.grid.2x2") }
            .tag(Tab.apps)

            NavigationStack {
                WatchDetailsView(probe: probe)
            }
            .tabItem { Label("Apple Watch", systemImage: "applewatch") }
            .tag(Tab.watch)

            NavigationStack {
                DiagnosticsView(probe: probe)
            }
            .tabItem { Label("Diagnostics", systemImage: "waveform.path.ecg") }
            .tag(Tab.diagnostics)

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Réglages", systemImage: "gearshape") }
            .tag(Tab.settings)
        }
    }
}
