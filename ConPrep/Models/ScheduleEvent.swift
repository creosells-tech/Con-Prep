import Foundation

struct ScheduleEvent: Identifiable, Codable, Equatable {
    let id: UUID
    var conventionId: UUID
    var title: String
    var day: Date
    var startTime: Date
    var endTime: Date
    var location: String
    var notes: String?

    init(
        id: UUID = UUID(),
        conventionId: UUID,
        title: String,
        day: Date,
        startTime: Date,
        endTime: Date,
        location: String,
        notes: String? = nil
    ) {
        self.id = id
        self.conventionId = conventionId
        self.title = title
        self.day = day
        self.startTime = startTime
        self.endTime = endTime
        self.location = location
        self.notes = notes
    }

    var timeRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return "\(formatter.string(from: startTime)) – \(formatter.string(from: endTime))"
    }
}
