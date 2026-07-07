import SwiftUI

struct ConventionListView: View {
    @EnvironmentObject private var dataStore: DataStore
    @State private var isShowingAddConvention = false

    private var sortedConventions: [Convention] {
        dataStore.conventions.sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if sortedConventions.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(sortedConventions) { convention in
                            NavigationLink(value: convention) {
                                ConventionRowCard(convention: convention)
                            }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        .onDelete(perform: deleteConventions)
                    }
                    .listStyle(.plain)
                }

                // Monetization placeholder: banner ad slot.
                AdBannerPlaceholderView()
                    .padding(.vertical, 8)
            }
            .navigationTitle("My Conventions")
            .navigationDestination(for: Convention.self) { convention in
                ConventionDetailView(convention: convention)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingAddConvention = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddConvention) {
                AddEditConventionView(convention: nil)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "suitcase.fill")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No conventions yet")
                .font(.headline)
            Text("Tap + to add your first convention and start prepping.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func deleteConventions(at offsets: IndexSet) {
        for index in offsets {
            dataStore.deleteConvention(sortedConventions[index])
        }
    }
}

#Preview {
    ConventionListView()
        .environmentObject(DataStore())
}
