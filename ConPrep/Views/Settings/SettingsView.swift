import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    Section("Preferences") {
                        Label("Notifications", systemImage: "bell")
                            .foregroundStyle(.secondary)
                        Label("Appearance", systemImage: "paintbrush")
                            .foregroundStyle(.secondary)
                        Label("Default Budget Currency", systemImage: "dollarsign.circle")
                            .foregroundStyle(.secondary)
                    }
                    .disabled(true)

                    Section("Data") {
                        Label("Export Convention Data", systemImage: "square.and.arrow.up")
                            .foregroundStyle(.secondary)
                    }
                    .disabled(true)

                    Section {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundStyle(.secondary)
                        }
                    } header: {
                        Text("About")
                    } footer: {
                        Text("More settings are coming in a future update.")
                    }
                }

                // Monetization placeholder: banner ad slot.
                AdBannerPlaceholderView()
                    .padding(.vertical, 8)
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
