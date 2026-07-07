import SwiftUI

/// Used for both adding a new convention and editing an existing one.
/// Pass `nil` to add; pass an existing `Convention` to edit.
struct AddEditConventionView: View {
    @EnvironmentObject private var dataStore: DataStore
    @Environment(\.dismiss) private var dismiss

    let convention: Convention?

    @State private var name: String
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var location: String
    @State private var budgetText: String
    @State private var selectedTemplateId: String?

    init(convention: Convention?) {
        self.convention = convention
        _name = State(initialValue: convention?.name ?? "")
        _startDate = State(initialValue: convention?.startDate ?? .now)
        _endDate = State(initialValue: convention?.endDate ?? .now.addingTimeInterval(86400))
        _location = State(initialValue: convention?.location ?? "")
        _budgetText = State(initialValue: convention.map { String(format: "%.2f", $0.budgetTotal) } ?? "")
        _selectedTemplateId = State(initialValue: nil)
    }

    private var isEditing: Bool { convention != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Convention Details") {
                    TextField("Name", text: $name)
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End Date", selection: $endDate, in: startDate..., displayedComponents: .date)
                    TextField("Location", text: $location)
                    HStack {
                        Text("Budget")
                        Spacer()
                        TextField("0.00", text: $budgetText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                if !isEditing {
                    Section("Packing List Template") {
                        Picker("Apply Template", selection: $selectedTemplateId) {
                            Text("None").tag(String?.none)
                            ForEach(PackingTemplates.all) { template in
                                Text(template.name).tag(String?.some(template.id))
                            }
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Convention" : "Add Convention")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let budget = Double(budgetText) ?? 0

        if var existing = convention {
            existing.name = name
            existing.startDate = startDate
            existing.endDate = endDate
            existing.location = location
            existing.budgetTotal = budget
            dataStore.updateConvention(existing)
        } else {
            let newConvention = Convention(
                name: name,
                startDate: startDate,
                endDate: endDate,
                location: location,
                budgetTotal: budget
            )
            let template = PackingTemplates.all.first { $0.id == selectedTemplateId }
            dataStore.addConvention(newConvention, applying: template)
        }

        dismiss()
    }
}

#Preview {
    AddEditConventionView(convention: nil)
        .environmentObject(DataStore())
}
