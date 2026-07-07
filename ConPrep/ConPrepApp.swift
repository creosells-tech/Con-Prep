import SwiftUI

@main
struct ConPrepApp: App {
    @StateObject private var dataStore = DataStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(dataStore)
        }
    }
}

/// Top-level tab bar: My Conventions and Settings.
struct RootTabView: View {
    var body: some View {
        TabView {
            ConventionListView()
                .tabItem {
                    Label("My Conventions", systemImage: "suitcase.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}
