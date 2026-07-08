import Foundation

/// Drives the Discover tab: fetches upcoming conventions from a
/// `ConDiscoveryProviding` source, caches the result locally, and tracks
/// which ones the user has already added to "My Conventions".
///
/// Refreshing happens when the app launches, only if the cached list is
/// missing or older than `refreshInterval` (~30 days) — iOS cannot run
/// app code on a guaranteed background schedule, so "every month" is
/// implemented as "check when opened, if it's been a month."
@MainActor
final class ConDiscoveryStore: ObservableObject {
    @Published private(set) var upcomingCons: [UpcomingCon] = []
    @Published private(set) var lastFetchDate: Date?
    @Published private(set) var isRefreshing = false
    @Published private(set) var lastError: String?
    @Published private(set) var addedConIds: Set<String> = []

    private let provider: ConDiscoveryProviding
    private let refreshInterval: TimeInterval = 60 * 60 * 24 * 30

    private let cacheFile = "upcomingCons.json"
    private let lastFetchDateKey = "ConDiscoveryStore.lastFetchDate"
    private let addedConIdsKey = "ConDiscoveryStore.addedConIds"

    init(provider: ConDiscoveryProviding = CuratedConDiscoveryProvider()) {
        self.provider = provider
        upcomingCons = load(cacheFile) ?? []
        lastFetchDate = UserDefaults.standard.object(forKey: lastFetchDateKey) as? Date
        addedConIds = Set(UserDefaults.standard.stringArray(forKey: addedConIdsKey) ?? [])
    }

    /// Call on app launch. Only performs a fetch if the cache is stale or empty.
    func refreshIfNeeded() async {
        let isStale = lastFetchDate.map { Date().timeIntervalSince($0) > refreshInterval } ?? true
        guard isStale else { return }
        await refresh()
    }

    /// Force a fetch regardless of staleness (manual refresh / pull-to-refresh).
    func refresh() async {
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            let fetched = try await provider.fetchUpcomingCons()
            upcomingCons = fetched.sorted { $0.startDate < $1.startDate }
            lastError = nil
            lastFetchDate = Date()
            save(upcomingCons, to: cacheFile)
            UserDefaults.standard.set(lastFetchDate, forKey: lastFetchDateKey)
        } catch {
            lastError = "Couldn't check for new conventions. Showing the last saved list."
        }
    }

    func isAdded(_ con: UpcomingCon) -> Bool {
        addedConIds.contains(con.id)
    }

    func markAdded(_ con: UpcomingCon) {
        addedConIds.insert(con.id)
        UserDefaults.standard.set(Array(addedConIds), forKey: addedConIdsKey)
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
