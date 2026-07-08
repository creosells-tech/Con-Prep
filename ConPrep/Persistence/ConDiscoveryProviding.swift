import Foundation

/// Abstraction over "where the Discover tab's convention listings come
/// from." `ConDiscoveryStore` only depends on this protocol, so swapping
/// the placeholder curated list below for a real network-backed source
/// (a conventions API, a search service, etc.) later is a drop-in change —
/// no call sites elsewhere in the app need to change.
protocol ConDiscoveryProviding {
    func fetchUpcomingCons() async throws -> [UpcomingCon]
}

/// Placeholder data source: a small hand-curated list of well-known anime
/// conventions. Dates/locations here are illustrative sample data, not a
/// live feed — there is no free public API for anime convention listings
/// today. Replace this type with a real implementation of
/// `ConDiscoveryProviding` (e.g. one backed by `URLSession`) when a data
/// source becomes available.
struct CuratedConDiscoveryProvider: ConDiscoveryProviding {
    func fetchUpcomingCons() async throws -> [UpcomingCon] {
        // A real implementation would perform a network request here, e.g.:
        // let (data, _) = try await URLSession.shared.data(from: feedURL)
        // return try JSONDecoder().decode([UpcomingCon].self, from: data)
        try await Task.sleep(nanoseconds: 400_000_000)
        return Self.sampleData
    }

    private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return Calendar.current.date(from: components) ?? Date()
    }

    private static let sampleData: [UpcomingCon] = [
        UpcomingCon(
            id: "otakon-2026",
            name: "Otakon",
            startDate: date(2026, 8, 7),
            endDate: date(2026, 8, 9),
            location: "Washington, D.C.",
            website: "https://www.otakon.com"
        ),
        UpcomingCon(
            id: "crunchyroll-expo-2026",
            name: "Crunchyroll Expo",
            startDate: date(2026, 8, 14),
            endDate: date(2026, 8, 16),
            location: "San Jose, CA",
            website: "https://www.crunchyroll-expo.com"
        ),
        UpcomingCon(
            id: "awa-2026",
            name: "Anime Weekend Atlanta",
            startDate: date(2026, 10, 1),
            endDate: date(2026, 10, 4),
            location: "Atlanta, GA",
            website: "https://awa-con.com"
        ),
        UpcomingCon(
            id: "youmacon-2026",
            name: "Youmacon",
            startDate: date(2026, 10, 29),
            endDate: date(2026, 11, 1),
            location: "Detroit, MI",
            website: "https://youmacon.com"
        ),
        UpcomingCon(
            id: "animenyc-2026",
            name: "Anime NYC",
            startDate: date(2026, 11, 20),
            endDate: date(2026, 11, 22),
            location: "New York, NY",
            website: "https://animenyc.com"
        ),
        UpcomingCon(
            id: "pmx-2026",
            name: "Pacific Media Expo",
            startDate: date(2026, 11, 27),
            endDate: date(2026, 11, 29),
            location: "Los Angeles, CA",
            website: nil
        ),
        UpcomingCon(
            id: "ala-2027",
            name: "Anime Los Angeles",
            startDate: date(2027, 1, 8),
            endDate: date(2027, 1, 11),
            location: "Ontario, CA",
            website: "https://animelosangeles.org"
        )
    ]
}
