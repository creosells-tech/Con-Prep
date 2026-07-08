import Foundation

/// A convention discovered from an external listing, shown on the Discover
/// tab before the user has added it to "My Conventions". `id` is a stable
/// slug (not a UUID) so the same convention is recognized across repeated
/// fetches and "already added" status can be tracked reliably.
struct UpcomingCon: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var startDate: Date
    var endDate: Date
    var location: String
    var website: String?

    var dateRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let calendar = Calendar.current
        if calendar.isDate(startDate, equalTo: endDate, toGranularity: .year) {
            let endFormatter = DateFormatter()
            endFormatter.dateFormat = "MMM d, yyyy"
            return "\(formatter.string(from: startDate)) – \(endFormatter.string(from: endDate))"
        } else {
            formatter.dateFormat = "MMM d, yyyy"
            return "\(formatter.string(from: startDate)) – \(formatter.string(from: endDate))"
        }
    }
}
