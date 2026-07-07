import SwiftUI

enum PackingCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case cosplay = "Cosplay"
    case electronics = "Electronics"
    case essentials = "Essentials"
    case merchMoney = "Merch Money"
    case other = "Other"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .cosplay: return "tshirt.fill"
        case .electronics: return "battery.100percent.bolt"
        case .essentials: return "checklist"
        case .merchMoney: return "banknote.fill"
        case .other: return "shippingbox.fill"
        }
    }

    var tint: Color {
        switch self {
        case .cosplay: return .pink
        case .electronics: return .blue
        case .essentials: return .green
        case .merchMoney: return .yellow
        case .other: return .purple
        }
    }
}

struct PackingItem: Identifiable, Codable, Equatable {
    let id: UUID
    var conventionId: UUID
    var name: String
    var category: PackingCategory
    var isPacked: Bool
    var isCustom: Bool

    init(
        id: UUID = UUID(),
        conventionId: UUID,
        name: String,
        category: PackingCategory,
        isPacked: Bool = false,
        isCustom: Bool = false
    ) {
        self.id = id
        self.conventionId = conventionId
        self.name = name
        self.category = category
        self.isPacked = isPacked
        self.isCustom = isCustom
    }
}
