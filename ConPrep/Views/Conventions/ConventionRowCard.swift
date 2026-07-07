import SwiftUI

struct ConventionRowCard: View {
    let convention: Convention

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(convention.name)
                    .font(.headline)
                Spacer()
                Text(convention.countdownText)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(countdownColor.opacity(0.15))
                    .foregroundStyle(countdownColor)
                    .clipShape(Capsule())
            }

            Label(convention.dateRangeText, systemImage: "calendar")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if !convention.location.isEmpty {
                Label(convention.location, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var countdownColor: Color {
        switch convention.countdownText {
        case "Happening now": return .green
        case "Completed": return .gray
        default: return .accentColor
        }
    }
}

#Preview {
    ConventionRowCard(convention: Convention(
        name: "Anime Expo",
        startDate: .now.addingTimeInterval(86400 * 30),
        endDate: .now.addingTimeInterval(86400 * 33),
        location: "Los Angeles, CA",
        budgetTotal: 500
    ))
    .padding()
}
