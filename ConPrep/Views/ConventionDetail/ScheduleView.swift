import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject private var dataStore: DataStore
    let conventionId: UUID

    @State private var isShowingAddEvent = false
    @State private var eventToEdit: ScheduleEvent?

    private var events: [ScheduleEvent] {
        dataStore.scheduleEvents(for: conventionId)
    }

    private var eventsByDay: [(day: Date, events: [ScheduleEvent])] {
        let grouped = Dictionary(grouping: events) { Calendar.current.startOfDay(for: $0.day) }
        return grouped
            .sorted { $0.key < $1.key }
            .map { (day: $0.key, events: $0.value.sorted { $0.startTime < $1.startTime }) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if events.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(eventsByDay, id: \.day) { group in
                            Section(header: Text(group.day, format: .dateTime.weekday(.wide).month().day())) {
                                ForEach(group.events) { event in
                                    Button {
                                        eventToEdit = event
                                    } label: {
                                        ScheduleEventRow(event: event)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .onDelete { offsets in
                                    for index in offsets {
                                        dataStore.deleteScheduleEvent(group.events[index])
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Schedule")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingAddEvent = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddEvent) {
                AddEditScheduleEventView(conventionId: conventionId, event: nil)
            }
            .sheet(item: $eventToEdit) { event in
                AddEditScheduleEventView(conventionId: conventionId, event: event)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "calendar")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("No events scheduled")
                .font(.headline)
            Text("Add panels, meetups, and photoshoots with the + button.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ScheduleEventRow: View {
    let event: ScheduleEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(event.title)
                .font(.headline)
                .foregroundStyle(.primary)
            Text(event.timeRangeText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Label(event.location, systemImage: "mappin.and.ellipse")
                .font(.caption)
                .foregroundStyle(.secondary)
            if let notes = event.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ScheduleView(conventionId: UUID())
        .environmentObject(DataStore())
}
