import SwiftUI

@main
struct ConPrepApp: App {
    @StateObject private var dataStore = DataStore()
    @StateObject private var discoveryStore = ConDiscoveryStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(dataStore)
                .environmentObject(discoveryStore)
        }
    }
}

/// Top-level tab bar: My Conventions, Discover, and Settings.
struct RootTabView: View {
    var body: some View {
        TabView {
            ConventionListView()
                .tabItem {
                    Label("My Conventions", systemImage: "suitcase.fill")
                }

            DiscoverConsView()
                .tabItem {
                    Label("Discover", systemImage: "globe")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}
