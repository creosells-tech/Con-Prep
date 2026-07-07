import SwiftUI

enum BudgetCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case badge = "Badge"
    case travel = "Travel"
    case lodging = "Lodging"
    case food = "Food"
    case merch = "Merch"
    case other = "Other"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .badge: return "ticket.fill"
        case .travel: return "car.fill"
        case .lodging: return "bed.double.fill"
        case .food: return "fork.knife"
        case .merch: return "bag.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .badge: return .indigo
        case .travel: return .orange
        case .lodging: return .teal
        case .food: return .red
        case .merch: return .mint
        case .other: return .gray
        }
    }
}

struct BudgetEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var conventionId: UUID
    var category: BudgetCategory
    var description: String
    var amount: Double
    var date: Date

    init(
        id: UUID = UUID(),
        conventionId: UUID,
        category: BudgetCategory,
        description: String,
        amount: Double,
        date: Date
    ) {
        self.id = id
        self.conventionId = conventionId
        self.category = category
        self.description = description
        self.amount = amount
        self.date = date
    }
}
