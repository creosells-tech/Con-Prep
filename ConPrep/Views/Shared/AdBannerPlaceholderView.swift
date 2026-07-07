import SwiftUI

/// Placeholder for a banner ad unit. Swap the contents of this view for a
/// real ad SDK's banner view (e.g. GADBannerView) when monetization is wired up.
struct AdBannerPlaceholderView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.secondary.opacity(0.15))
            .frame(height: 50)
            .overlay {
                Text("Ad Placeholder — Banner 320×50")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
    }
}

#Preview {
    AdBannerPlaceholderView()
}
