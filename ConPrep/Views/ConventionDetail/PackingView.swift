import SwiftUI

struct PackingView: View {
    @EnvironmentObject private var dataStore: DataStore
    let conventionId: UUID

    @State private var isShowingAddItem = false
    @State private var newItemName = ""
    @State private var newItemCategory: PackingCategory = .essentials

    private var items: [PackingItem] {
        dataStore.packingItems(for: conventionId)
    }

    private var progress: Double {
        dataStore.packedProgress(for: conventionId)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                VStack(spacing: 4) {
                    ProgressView(value: progress)
                        .tint(.accentColor)
                    HStack {
                        Text("\(items.filter(\.isPacked).count) of \(items.count) packed")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(Int(progress * 100))%")
                            .font(.caption.weight(.semibold))
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                if items.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "checklist")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        Text("No packing items yet")
                            .font(.headline)
                        Text("Add items with the + button above.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(PackingCategory.allCases) { category in
                            let categoryItems = items.filter { $0.category == category }
                            if !categoryItems.isEmpty {
                                Section {
                                    ForEach(categoryItems) { item in
                                        PackingItemRow(item: item) {
                                            dataStore.togglePacked(item)
                                        }
                                    }
                                    .onDelete { offsets in
                                        for index in offsets {
                                            dataStore.deletePackingItem(categoryItems[index])
                                        }
                                    }
                                } header: {
                                    Label(category.rawValue, systemImage: category.symbolName)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Packing")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        newItemName = ""
                        newItemCategory = .essentials
                        isShowingAddItem = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddItem) {
                addItemSheet
            }
        }
    }

    private var addItemSheet: some View {
        NavigationStack {
            Form {
                TextField("Item name", text: $newItemName)
                Picker("Category", selection: $newItemCategory) {
                    ForEach(PackingCategory.allCases) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isShowingAddItem = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let item = PackingItem(
                            conventionId: conventionId,
                            name: newItemName,
                            category: newItemCategory,
                            isCustom: true
                        )
                        dataStore.addPackingItem(item)
                        isShowingAddItem = false
                    }
                    .disabled(newItemName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

private struct PackingItemRow: View {
    let item: PackingItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack {
                Image(systemName: item.isPacked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isPacked ? .green : .secondary)
                    .font(.title3)
                Text(item.name)
                    .strikethrough(item.isPacked)
                    .foregroundStyle(item.isPacked ? .secondary : .primary)
                Spacer()
                if item.isCustom {
                    Text("Custom")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PackingView(conventionId: UUID())
        .environmentObject(DataStore())
}
