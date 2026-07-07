import Foundation

struct Convention: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var startDate: Date
    var endDate: Date
    var location: String
    var budgetTotal: Double

    init(
        id: UUID = UUID(),
        name: String,
        startDate: Date,
        endDate: Date,
        location: String,
        budgetTotal: Double
    ) {
        self.id = id
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.budgetTotal = budgetTotal
    }

    /// Human-readable countdown used on the My Conventions list.
    var countdownText: String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)

        if today < start {
            let days = calendar.dateComponents([.day], from: today, to: start).day ?? 0
            return days == 1 ? "1 day to go" : "\(days) days to go"
        } else if today >= start && today <= end {
            return "Happening now"
        } else {
            return "Completed"
        }
    }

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
