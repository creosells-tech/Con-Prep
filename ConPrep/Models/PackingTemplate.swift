import Foundation

/// A single preset row inside a `PackingListTemplate`.
struct PackingTemplateItem {
    let name: String
    let category: PackingCategory
}

/// A named preset packing list a user can apply when creating a convention.
struct PackingListTemplate: Identifiable {
    let id: String
    let name: String
    let items: [PackingTemplateItem]
}

enum PackingTemplates {
    static let all: [PackingListTemplate] = [
        cosplayConEssentials,
        dayTripEssentials,
        multiDayCon
    ]

    static let cosplayConEssentials = PackingListTemplate(
        id: "cosplay-con-essentials",
        name: "Cosplay Con Essentials",
        items: [
            PackingTemplateItem(name: "Cosplay costume(s)", category: .cosplay),
            PackingTemplateItem(name: "Wig(s) + wig cap", category: .cosplay),
            PackingTemplateItem(name: "Cosplay props/weapons", category: .cosplay),
            PackingTemplateItem(name: "Makeup kit", category: .cosplay),
            PackingTemplateItem(name: "Sewing/repair kit", category: .cosplay),
            PackingTemplateItem(name: "Fabric glue / double-sided tape", category: .cosplay),
            PackingTemplateItem(name: "Contact lenses + solution", category: .cosplay),
            PackingTemplateItem(name: "Phone charger", category: .electronics),
            PackingTemplateItem(name: "Portable battery pack", category: .electronics),
            PackingTemplateItem(name: "Camera", category: .electronics),
            PackingTemplateItem(name: "Badge / registration confirmation", category: .essentials),
            PackingTemplateItem(name: "ID / wallet", category: .essentials),
            PackingTemplateItem(name: "Comfortable backup shoes", category: .essentials),
            PackingTemplateItem(name: "Water bottle", category: .essentials),
            PackingTemplateItem(name: "Pain relievers / first aid", category: .essentials),
            PackingTemplateItem(name: "Cash for artist alley", category: .merchMoney),
            PackingTemplateItem(name: "Foldable tote bag for haul", category: .merchMoney)
        ]
    )

    static let dayTripEssentials = PackingListTemplate(
        id: "day-trip-essentials",
        name: "Day-Trip Essentials",
        items: [
            PackingTemplateItem(name: "Badge / ticket", category: .essentials),
            PackingTemplateItem(name: "ID / wallet", category: .essentials),
            PackingTemplateItem(name: "Comfortable shoes", category: .essentials),
            PackingTemplateItem(name: "Small backpack", category: .essentials),
            PackingTemplateItem(name: "Snacks", category: .essentials),
            PackingTemplateItem(name: "Phone charger / power bank", category: .electronics),
            PackingTemplateItem(name: "Cash for merch", category: .merchMoney),
            PackingTemplateItem(name: "Bag for purchases", category: .merchMoney)
        ]
    )

    static let multiDayCon = PackingListTemplate(
        id: "multi-day-con",
        name: "Multi-Day Con",
        items: [
            PackingTemplateItem(name: "Badge / registration confirmation", category: .essentials),
            PackingTemplateItem(name: "ID / wallet", category: .essentials),
            PackingTemplateItem(name: "Toiletries", category: .essentials),
            PackingTemplateItem(name: "Medications", category: .essentials),
            PackingTemplateItem(name: "Change of clothes per day", category: .essentials),
            PackingTemplateItem(name: "Comfortable shoes", category: .essentials),
            PackingTemplateItem(name: "Reusable water bottle", category: .essentials),
            PackingTemplateItem(name: "Cosplay costume(s)", category: .cosplay),
            PackingTemplateItem(name: "Wig(s) + styling kit", category: .cosplay),
            PackingTemplateItem(name: "Cosplay repair kit", category: .cosplay),
            PackingTemplateItem(name: "Phone charger", category: .electronics),
            PackingTemplateItem(name: "Portable battery pack", category: .electronics),
            PackingTemplateItem(name: "Camera + charger", category: .electronics),
            PackingTemplateItem(name: "Room key / hotel confirmation", category: .essentials),
            PackingTemplateItem(name: "Cash + card for merch", category: .merchMoney),
            PackingTemplateItem(name: "Foldable duffel for haul", category: .merchMoney)
        ]
    )
}
