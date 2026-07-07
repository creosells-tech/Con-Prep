import SwiftUI

/// Used for both adding a new schedule event and editing an existing one.
/// Pass `nil` for `event` to add.
struct AddEditScheduleEventView: View {
    @EnvironmentObject private var dataStore: DataStore
    @Environment(\.dismiss) private var dismiss

    let conventionId: UUID
    let event: ScheduleEvent?

    @State private var title: String
    @State private var day: Date
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var location: String
    @State private var notes: String

    init(conventionId: UUID, event: ScheduleEvent?) {
        self.conventionId = conventionId
        self.event = event
        _title = State(initialValue: event?.title ?? "")
        _day = State(initialValue: event?.day ?? .now)
        _startTime = State(initialValue: event?.startTime ?? .now)
        _endTime = State(initialValue: event?.endTime ?? .now.addingTimeInterval(3600))
        _location = State(initialValue: event?.location ?? "")
        _notes = State(initialValue: event?.notes ?? "")
    }

    private var isEditing: Bool { event != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Event Details") {
                    TextField("Title", text: $title)
                    DatePicker("Day", selection: $day, displayedComponents: .date)
                    DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End Time", selection: $endTime, displayedComponents: .hourAndMinute)
                    TextField("Location", text: $location)
                }

                Section("Notes (Optional)") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }

                if isEditing {
                    Section {
                        Button("Delete Event", role: .destructive) {
                            if let event {
                                dataStore.deleteScheduleEvent(event)
                            }
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Event" : "Add Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        if var existing = event {
            existing.title = title
            existing.day = day
            existing.startTime = startTime
            existing.endTime = endTime
            existing.location = location
            existing.notes = trimmedNotes.isEmpty ? nil : trimmedNotes
            dataStore.updateScheduleEvent(existing)
        } else {
            let newEvent = ScheduleEvent(
                conventionId: conventionId,
                title: title,
                day: day,
                startTime: startTime,
                endTime: endTime,
                location: location,
                notes: trimmedNotes.isEmpty ? nil : trimmedNotes
            )
            dataStore.addScheduleEvent(newEvent)
        }

        dismiss()
    }
}

#Preview {
    AddEditScheduleEventView(conventionId: UUID(), event: nil)
        .environmentObject(DataStore())
}
