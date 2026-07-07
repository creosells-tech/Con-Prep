import SwiftUI
import Charts

/// Simple bar chart showing budget spend broken down by category.
struct CategoryChartView: View {
    let data: [(category: BudgetCategory, total: Double)]

    var body: some View {
        if data.isEmpty {
            Text("Add an expense to see your spending breakdown.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 120)
        } else {
            Chart(data, id: \.category) { entry in
                BarMark(
                    x: .value("Amount", entry.total),
                    y: .value("Category", entry.category.rawValue)
                )
                .foregroundStyle(entry.category.color)
                .annotation(position: .trailing) {
                    Text(entry.total, format: .currency(code: "USD"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: CGFloat(data.count) * 40 + 20)
        }
    }
}

#Preview {
    CategoryChartView(data: [
        (.badge, 85),
        (.travel, 220),
        (.food, 60)
    ])
    .padding()
}
