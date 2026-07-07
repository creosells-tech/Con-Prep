import SwiftUI

struct ConventionDetailView: View {
    @EnvironmentObject private var dataStore: DataStore
    @Environment(\.dismiss) private var dismiss

    let conventionId: UUID
    @State private var isShowingEdit = false

    init(convention: Convention) {
        self.conventionId = convention.id
    }

    /// Always reads the latest copy from the store so edits are reflected immediately.
    private var convention: Convention? {
        dataStore.conventions.first { $0.id == conventionId }
    }

    var body: some View {
        Group {
            if let convention {
                TabView {
                    PackingView(conventionId: convention.id)
                        .tabItem { Label("Packing", systemImage: "suitcase.fill") }

                    ScheduleView(conventionId: convention.id)
                        .tabItem { Label("Schedule", systemImage: "calendar") }

                    BudgetView(convention: convention)
                        .tabItem { Label("Budget", systemImage: "dollarsign.circle.fill") }
                }
                .navigationTitle(convention.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { isShowingEdit = true }
                    }
                }
                .sheet(isPresented: $isShowingEdit) {
                    AddEditConventionView(convention: convention)
                }
            } else {
                // Convention was deleted while this screen was open.
                Color.clear.onAppear { dismiss() }
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    NavigationStack {
        ConventionDetailView(convention: Convention(
            name: "Anime Expo",
            startDate: .now,
            endDate: .now.addingTimeInterval(86400 * 3),
            location: "Los Angeles, CA",
            budgetTotal: 500
        ))
    }
    .environmentObject(DataStore())
}
