import Foundation

/// Local, offline-only data store. Everything is persisted to small JSON
/// files in the app's Documents directory — no backend, no network calls.
@MainActor
final class DataStore: ObservableObject {
    @Published private(set) var conventions: [Convention] = []
    @Published private(set) var packingItems: [PackingItem] = []
    @Published private(set) var scheduleEvents: [ScheduleEvent] = []
    @Published private(set) var budgetEntries: [BudgetEntry] = []

    private let conventionsFile = "conventions.json"
    private let packingItemsFile = "packingItems.json"
    private let scheduleEventsFile = "scheduleEvents.json"
    private let budgetEntriesFile = "budgetEntries.json"

    init() {
        conventions = load(conventionsFile) ?? []
        packingItems = load(packingItemsFile) ?? []
        scheduleEvents = load(scheduleEventsFile) ?? []
        budgetEntries = load(budgetEntriesFile) ?? []
    }

    // MARK: - Conventions

    func addConvention(_ convention: Convention, applying template: PackingListTemplate?) {
        conventions.append(convention)
        if let template {
            let newItems = template.items.map {
                PackingItem(conventionId: convention.id, name: $0.name, category: $0.category)
            }
            packingItems.append(contentsOf: newItems)
        }
        save(conventions, to: conventionsFile)
        save(packingItems, to: packingItemsFile)

        // Monetization hook: this is where an interstitial ad would be
        // presented after the user successfully adds a new convention
        // (e.g. AdManager.shared.presentInterstitial()).
    }

    func updateConvention(_ convention: Convention) {
        guard let index = conventions.firstIndex(where: { $0.id == convention.id }) else { return }
        conventions[index] = convention
        save(conventions, to: conventionsFile)
    }

    func deleteConvention(_ convention: Convention) {
        conventions.removeAll { $0.id == convention.id }
        packingItems.removeAll { $0.conventionId == convention.id }
        scheduleEvents.removeAll { $0.conventionId == convention.id }
        budgetEntries.removeAll { $0.conventionId == convention.id }
        save(conventions, to: conventionsFile)
        save(packingItems, to: packingItemsFile)
        save(scheduleEvents, to: scheduleEventsFile)
        save(budgetEntries, to: budgetEntriesFile)
    }

    // MARK: - Packing

    func packingItems(for conventionId: UUID) -> [PackingItem] {
        packingItems
            .filter { $0.conventionId == conventionId }
            .sorted { $0.name < $1.name }
    }

    func packedProgress(for conventionId: UUID) -> Double {
        let items = packingItems(for: conventionId)
        guard !items.isEmpty else { return 0 }
        let packedCount = items.filter(\.isPacked).count
        return Double(packedCount) / Double(items.count)
    }

    func addPackingItem(_ item: PackingItem) {
        packingItems.append(item)
        save(packingItems, to: packingItemsFile)
    }

    func togglePacked(_ item: PackingItem) {
        guard let index = packingItems.firstIndex(where: { $0.id == item.id }) else { return }
        packingItems[index].isPacked.toggle()
        save(packingItems, to: packingItemsFile)
    }

    func deletePackingItem(_ item: PackingItem) {
        packingItems.removeAll { $0.id == item.id }
        save(packingItems, to: packingItemsFile)
    }

    // MARK: - Schedule

    func scheduleEvents(for conventionId: UUID) -> [ScheduleEvent] {
        scheduleEvents
            .filter { $0.conventionId == conventionId }
            .sorted { $0.startTime < $1.startTime }
    }

    func addScheduleEvent(_ event: ScheduleEvent) {
        scheduleEvents.append(event)
        save(scheduleEvents, to: scheduleEventsFile)
    }

    func updateScheduleEvent(_ event: ScheduleEvent) {
        guard let index = scheduleEvents.firstIndex(where: { $0.id == event.id }) else { return }
        scheduleEvents[index] = event
        save(scheduleEvents, to: scheduleEventsFile)
    }

    func deleteScheduleEvent(_ event: ScheduleEvent) {
        scheduleEvents.removeAll { $0.id == event.id }
        save(scheduleEvents, to: scheduleEventsFile)
    }

    // MARK: - Budget

    func budgetEntries(for conventionId: UUID) -> [BudgetEntry] {
        budgetEntries
            .filter { $0.conventionId == conventionId }
            .sorted { $0.date > $1.date }
    }

    func totalSpent(for conventionId: UUID) -> Double {
        budgetEntries(for: conventionId).reduce(0) { $0 + $1.amount }
    }

    func spentByCategory(for conventionId: UUID) -> [(category: BudgetCategory, total: Double)] {
        let entries = budgetEntries(for: conventionId)
        return BudgetCategory.allCases.compactMap { category in
            let total = entries.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
            return total > 0 ? (category, total) : nil
        }
    }

    func addBudgetEntry(_ entry: BudgetEntry) {
        budgetEntries.append(entry)
        save(budgetEntries, to: budgetEntriesFile)
    }

    func updateBudgetEntry(_ entry: BudgetEntry) {
        guard let index = budgetEntries.firstIndex(where: { $0.id == entry.id }) else { return }
        budgetEntries[index] = entry
        save(budgetEntries, to: budgetEntriesFile)
    }

    func deleteBudgetEntry(_ entry: BudgetEntry) {
        budgetEntries.removeAll { $0.id == entry.id }
        save(budgetEntries, to: budgetEntriesFile)
    }

    // MARK: - File I/O

    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func load<T: Decodable>(_ filename: String) -> T? {
        let url = documentsDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func save<T: Encodable>(_ value: T, to filename: String) {
        let url = documentsDirectory.appendingPathComponent(filename)
        guard let data = try? JSONEncoder().encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
