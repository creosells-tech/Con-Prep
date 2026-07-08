import SwiftUI

struct DiscoverConsView: View {
    @EnvironmentObject private var dataStore: DataStore
    @EnvironmentObject private var discoveryStore: ConDiscoveryStore

    var body: some View {
        NavigationStack {
            Group {
                if discoveryStore.upcomingCons.isEmpty && discoveryStore.isRefreshing {
                    ProgressView("Checking for conventions…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if discoveryStore.upcomingCons.isEmpty {
                    emptyState
                } else {
                    List {
                        if let error = discoveryStore.lastError {
                            Label(error, systemImage: "exclamationmark.triangle")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }

                        Section {
                            ForEach(discoveryStore.upcomingCons) { con in
                                UpcomingConRow(
                                    con: con,
                                    isAdded: discoveryStore.isAdded(con),
                                    onAdd: { addToMyConventions(con) }
                                )
                            }
                        } footer: {
                            if let lastFetchDate = discoveryStore.lastFetchDate {
                                Text("Last checked \(lastFetchDate, format: .relative(presentation: .named))")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Discover Cons")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await discoveryStore.refresh() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(discoveryStore.isRefreshing)
                }
            }
            .refreshable {
                await discoveryStore.refresh()
            }
            .task {
                await discoveryStore.refreshIfNeeded()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "globe")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No conventions found")
                .font(.headline)
            Text("Pull to refresh to check for upcoming conventions.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func addToMyConventions(_ con: UpcomingCon) {
        let convention = Convention(
            name: con.name,
            startDate: con.startDate,
            endDate: con.endDate,
            location: con.location,
            budgetTotal: 0
        )
        dataStore.addConvention(convention, applying: nil)
        discoveryStore.markAdded(con)
    }
}

private struct UpcomingConRow: View {
    let con: UpcomingCon
    let isAdded: Bool
    let onAdd: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(con.name)
                    .font(.headline)
                Label(con.dateRangeText, systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Label(con.location, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: onAdd) {
                if isAdded {
                    Label("Added", systemImage: "checkmark")
                } else {
                    Label("Add", systemImage: "plus")
                }
            }
            .buttonStyle(.bordered)
            .disabled(isAdded)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DiscoverConsView()
        .environmentObject(DataStore())
        .environmentObject(ConDiscoveryStore())
}
